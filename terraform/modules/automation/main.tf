# Automation Module - Zero Trust Auto-Remediation

# Lambda function for security response
resource "aws_lambda_function" "security_response" {
  filename         = data.archive_file.security_response.output_path
  function_name    = "${var.project_name}-${var.environment}-security-response"
  role             = aws_iam_role.lambda_security_response.arn
  handler          = "index.handler"
  source_code_hash = data.archive_file.security_response.output_base64sha256
  runtime          = "python3.9"
  timeout          = 60

  environment {
    variables = {
      SNS_TOPIC_ARN = var.security_alerts_topic_arn
      PROJECT_NAME  = var.project_name
      ENVIRONMENT   = var.environment
    }
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-security-response"
  })
}

# Lambda function code
data "archive_file" "security_response" {
  type        = "zip"
  output_path = "/tmp/security_response.zip"
  source {
    content = templatefile("${path.module}/lambda/security_response.py", {
      sns_topic_arn = var.security_alerts_topic_arn
    })
    filename = "index.py"
  }
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_security_response" {
  name = "${var.project_name}-${var.environment}-lambda-security-response"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for Lambda
resource "aws_iam_role_policy" "lambda_security_response" {
  name = "${var.project_name}-${var.environment}-lambda-security-response-policy"
  role = aws_iam_role.lambda_security_response.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = var.security_alerts_topic_arn
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeSecurityGroups",
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:DescribeInstances",
          "ec2:StopInstances"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "guardduty:GetFindings",
          "guardduty:ArchiveFindings"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "wafv2:GetWebACL",
          "wafv2:UpdateWebACL"
        ]
        Resource = "*"
      }
    ]
  })
}

# EventBridge targets for automated response
resource "aws_cloudwatch_event_target" "guardduty_response" {
  rule      = data.aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = "GuardDutyResponseTarget"
  arn       = aws_lambda_function.security_response.arn
}

resource "aws_cloudwatch_event_target" "config_response" {
  rule      = data.aws_cloudwatch_event_rule.config_compliance.name
  target_id = "ConfigComplianceTarget"
  arn       = aws_lambda_function.security_response.arn
}

# Lambda permissions for EventBridge
resource "aws_lambda_permission" "allow_eventbridge_guardduty" {
  statement_id  = "AllowExecutionFromEventBridgeGuardDuty"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_response.function_name
  principal     = "events.amazonaws.com"
  source_arn    = data.aws_cloudwatch_event_rule.guardduty_findings.arn
}

resource "aws_lambda_permission" "allow_eventbridge_config" {
  statement_id  = "AllowExecutionFromEventBridgeConfig"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_response.function_name
  principal     = "events.amazonaws.com"
  source_arn    = data.aws_cloudwatch_event_rule.config_compliance.arn
}

# Systems Manager Automation Document for Incident Response
resource "aws_ssm_document" "incident_response" {
  name            = "${var.project_name}-${var.environment}-incident-response"
  document_type   = "Automation"
  document_format = "YAML"

  content = templatefile("${path.module}/ssm/incident_response.yaml", {
    project_name = var.project_name
    environment  = var.environment
  })

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-incident-response"
  })
}

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "lambda_security_response" {
  name              = "/aws/lambda/${aws_lambda_function.security_response.function_name}"
  retention_in_days = 14

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-lambda-logs"
  })
}

# Data sources
data "aws_cloudwatch_event_rule" "guardduty_findings" {
  name = "${var.project_name}-${var.environment}-guardduty-findings"
}

data "aws_cloudwatch_event_rule" "config_compliance" {
  name = "${var.project_name}-${var.environment}-config-compliance"
}