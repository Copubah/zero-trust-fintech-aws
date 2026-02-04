# Development Environment Configuration

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Configuration provided via backend.conf file
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment   = "dev"
      Project       = var.project_name
      ManagedBy     = "Terraform"
      SecurityLevel = "ZeroTrust"
    }
  }
}

# Call the main module
module "zero_trust_infrastructure" {
  source = "../../"

  # General Configuration
  aws_region   = var.aws_region
  project_name = var.project_name
  environment  = "dev"

  # Network Configuration
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  db_subnet_cidrs      = var.db_subnet_cidrs

  # Database Configuration
  db_instance_class    = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
  db_name              = var.db_name
  db_username          = var.db_username

  # Application Configuration
  app_image     = var.app_image
  app_port      = var.app_port
  app_cpu       = var.app_cpu
  app_memory    = var.app_memory
  desired_count = var.desired_count

  # Logging Configuration
  log_retention_days = var.log_retention_days
}