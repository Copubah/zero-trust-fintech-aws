# Logging Module Outputs

output "cloudtrail_arn" {
  description = "CloudTrail ARN"
  value       = aws_cloudtrail.main.arn
}

output "cloudtrail_bucket_name" {
  description = "CloudTrail S3 bucket name"
  value       = aws_s3_bucket.cloudtrail.bucket
}

output "log_bucket_name" {
  description = "S3 bucket name for logs"
  value       = aws_s3_bucket.cloudtrail.bucket
}

output "findings_bucket_id" {
  description = "S3 bucket ID for findings"
  value       = aws_s3_bucket.findings.id
}

output "findings_bucket_arn" {
  description = "S3 bucket ARN for findings"
  value       = aws_s3_bucket.findings.arn
}

output "security_alerts_topic_arn" {
  description = "SNS topic ARN for security alerts"
  value       = aws_sns_topic.security_alerts.arn
}

output "vpc_flow_logs_group_name" {
  description = "VPC Flow Logs CloudWatch group name"
  value       = aws_cloudwatch_log_group.vpc_flow_logs.name
}

output "dashboard_url" {
  description = "CloudWatch Dashboard URL"
  value       = "https://${data.aws_region.current.name}.console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}