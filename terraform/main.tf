# Main Terraform configuration for Zero Trust Architecture
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend config file
    # terraform init -backend-config=backend.conf
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment   = var.environment
      Project       = var.project_name
      ManagedBy     = "Terraform"
      SecurityLevel = "ZeroTrust"
      Compliance    = "PCI-DSS,SOC2"
    }
  }
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = data.aws_availability_zones.available.names

  # Subnet CIDRs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  db_subnet_cidrs      = var.db_subnet_cidrs

  enable_dns_hostnames = true
  enable_dns_support   = true
  enable_nat_gateway   = true
  single_nat_gateway   = var.environment == "dev" ? true : false

  tags = local.common_tags
}

# Security Module
module "security" {
  source = "./modules/security"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  vpc_cidr     = var.vpc_cidr

  # Subnet IDs
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  db_subnet_ids      = module.vpc.db_subnet_ids

  tags = local.common_tags
}

# Identity Module
module "identity" {
  source = "./modules/identity"

  project_name = var.project_name
  environment  = var.environment

  # Cognito configuration
  cognito_domain_prefix = "${var.project_name}-${var.environment}"
  mfa_configuration     = "ON"

  tags = local.common_tags
}

# Data Module
module "data" {
  source = "./modules/data"

  project_name = var.project_name
  environment  = var.environment

  # Database configuration
  db_instance_class    = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
  db_name              = var.db_name
  db_username          = var.db_username

  # Security
  vpc_id               = module.vpc.vpc_id
  db_subnet_group_name = module.vpc.db_subnet_group_name
  db_security_group_id = module.security.db_security_group_id
  kms_key_id           = module.security.kms_key_id

  tags = local.common_tags
}

# Compute Module
module "compute" {
  source = "./modules/compute"

  project_name = var.project_name
  environment  = var.environment

  # Network configuration
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  # Security groups
  alb_security_group_id = module.security.alb_security_group_id
  ecs_security_group_id = module.security.ecs_security_group_id

  # Application configuration
  app_image     = var.app_image
  app_port      = var.app_port
  app_cpu       = var.app_cpu
  app_memory    = var.app_memory
  desired_count = var.desired_count

  # Database connection
  db_endpoint = module.data.db_endpoint
  db_name     = var.db_name

  # Identity
  cognito_user_pool_id = module.identity.cognito_user_pool_id

  tags = local.common_tags
}

# Logging Module
module "logging" {
  source = "./modules/logging"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.vpc.vpc_id

  # S3 bucket for logs
  log_retention_days = var.log_retention_days

  tags = local.common_tags
}

# Threat Detection Module
module "threat_detection" {
  source = "./modules/threat_detection"

  project_name = var.project_name
  environment  = var.environment

  # S3 bucket for findings
  findings_bucket_id = module.logging.findings_bucket_id

  tags = local.common_tags
}

# Automation Module
module "automation" {
  source = "./modules/automation"

  project_name = var.project_name
  environment  = var.environment

  # SNS topic for alerts
  security_alerts_topic_arn = module.logging.security_alerts_topic_arn

  tags = local.common_tags
}

# Local values
locals {
  common_tags = {
    Environment   = var.environment
    Project       = var.project_name
    ManagedBy     = "Terraform"
    SecurityLevel = "ZeroTrust"
    Compliance    = "PCI-DSS,SOC2"
  }
}