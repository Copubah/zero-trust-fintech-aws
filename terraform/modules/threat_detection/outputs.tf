# Threat Detection Module Outputs

output "guardduty_detector_id" {
  description = "GuardDuty Detector ID"
  value       = aws_guardduty_detector.main.id
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = aws_securityhub_account.main.arn
}

output "config_recorder_name" {
  description = "AWS Config Recorder Name"
  value       = aws_config_configuration_recorder.main.name
}

output "guardduty_findings_alarm_arn" {
  description = "GuardDuty findings CloudWatch alarm ARN"
  value       = aws_cloudwatch_metric_alarm.guardduty_findings.arn
}

output "failed_logins_alarm_arn" {
  description = "Failed logins CloudWatch alarm ARN"
  value       = aws_cloudwatch_metric_alarm.failed_logins.arn
}