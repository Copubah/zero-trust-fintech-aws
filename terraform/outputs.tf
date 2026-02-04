# Outputs for Zero Trust Architecture

# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

# Load Balancer Outputs
output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the load balancer"
  value       = module.compute.alb_zone_id
}

# ECS Outputs
output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.compute.ecs_cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = module.compute.ecs_service_name
}

# Database Outputs
output "db_endpoint" {
  description = "RDS instance endpoint"
  value       = module.data.db_endpoint
  sensitive   = true
}

output "db_port" {
  description = "RDS instance port"
  value       = module.data.db_port
}

# Identity Outputs
output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.identity.cognito_user_pool_id
}

output "cognito_user_pool_client_id" {
  description = "Cognito User Pool Client ID"
  value       = module.identity.cognito_user_pool_client_id
}

output "cognito_domain" {
  description = "Cognito Domain"
  value       = module.identity.cognito_domain
}

# Security Outputs
output "kms_key_id" {
  description = "KMS Key ID for encryption"
  value       = module.security.kms_key_id
}

# Logging Outputs
output "cloudtrail_arn" {
  description = "CloudTrail ARN"
  value       = module.logging.cloudtrail_arn
}

output "log_bucket_name" {
  description = "S3 bucket name for logs"
  value       = module.logging.log_bucket_name
}

# Threat Detection Outputs
output "guardduty_detector_id" {
  description = "GuardDuty Detector ID"
  value       = module.threat_detection.guardduty_detector_id
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = module.threat_detection.security_hub_arn
}