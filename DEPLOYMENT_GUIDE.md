# Zero Trust Architecture Deployment Guide

## Prerequisites

### Required Tools
```bash
# Install Terraform
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
sudo apt-get update && sudo apt-get install terraform

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Verify installations
terraform --version
aws --version
```

### AWS Configuration
```bash
# Configure AWS credentials
aws configure
# Enter your Access Key ID, Secret Access Key, Region, and Output format

# Verify access
aws sts get-caller-identity
```

### Required AWS Permissions
Your AWS user/role needs the following permissions:
- EC2 full access
- VPC full access
- RDS full access
- ECS full access
- IAM full access
- S3 full access
- CloudWatch full access
- GuardDuty full access
- Security Hub full access
- AWS Config full access
- Lambda full access
- EventBridge full access
- Systems Manager full access

## Step-by-Step Deployment

### Step 1: Setup Backend Infrastructure

```bash
# Clone the repository
git clone <repository-url>
cd zero-trust-architecture

# Make scripts executable
chmod +x terraform/scripts/*.sh

# Setup Terraform backend (S3 + DynamoDB)
./terraform/scripts/setup-backend.sh
```

This script creates:
- S3 bucket for Terraform state storage
- DynamoDB table for state locking
- Proper encryption and access controls

### Step 2: Initialize Development Environment

```bash
# Navigate to dev environment
cd terraform/environments/dev

# Initialize Terraform with backend configuration
terraform init -backend-config=backend.conf

# Validate configuration
terraform validate

# Review the planned changes
terraform plan -var-file="dev.tfvars"
```

### Step 3: Deploy Development Environment

```bash
# Deploy using the deployment script
cd ../../../  # Back to root directory
./terraform/scripts/deploy.sh dev apply

# Or deploy manually
cd terraform/environments/dev
terraform apply -var-file="dev.tfvars" -auto-approve
```

### Step 4: Verify Deployment

```bash
# Check outputs
terraform output

# Verify resources in AWS Console:
# - VPC and subnets created
# - Security groups configured
# - ECS cluster running
# - RDS instance available
# - GuardDuty enabled
# - Security Hub activated
```

### Step 5: Deploy Staging Environment

```bash
# Update backend configuration for staging
# Edit terraform/environments/staging/backend.conf
# Change bucket name and key path

# Deploy staging
./terraform/scripts/deploy.sh staging apply
```

### Step 6: Deploy Production Environment

```bash
# Update backend configuration for production
# Edit terraform/environments/prod/backend.conf
# Change bucket name and key path

# Deploy production (with extra confirmation)
./terraform/scripts/deploy.sh prod apply
```

## Configuration Customization

### Environment-Specific Variables

Edit the `.tfvars` files for each environment:

Development (dev.tfvars):
```hcl
# Smaller resources for cost optimization
db_instance_class    = "db.t3.micro"
app_cpu             = 256
app_memory          = 512
desired_count       = 1
log_retention_days  = 7
```

Production (prod.tfvars):
```hcl
# Larger resources for performance
db_instance_class    = "db.r5.large"
app_cpu             = 1024
app_memory          = 2048
desired_count       = 3
log_retention_days  = 90
```

### Network Configuration

Customize CIDR blocks for each environment:

```hcl
# Development
vpc_cidr = "10.0.0.0/16"

# Staging  
vpc_cidr = "10.1.0.0/16"

# Production
vpc_cidr = "10.2.0.0/16"
```

### Application Configuration

Update application settings:

```hcl
# Replace with your application image
app_image = "your-registry/your-app:latest"

# Configure application port
app_port = 8080

# Set resource requirements
app_cpu    = 512
app_memory = 1024
```

## Security Configuration

### Cognito Setup

After deployment, configure Cognito:

1. Access Cognito Console
2. Configure User Pool:
   - Set password policy
   - Enable MFA
   - Configure email verification
3. Create Users:
   - Add initial admin users
   - Force password change on first login

### Certificate Configuration

Update the ACM certificate domain:

```hcl
# In terraform/modules/compute/main.tf
resource "aws_acm_certificate" "main" {
  domain_name       = "your-domain.com"  # Update this
  validation_method = "DNS"
}
```

### WAF Rules Customization

Customize WAF rules in `terraform/modules/compute/main.tf`:

```hcl
# Add custom rules for your application
rule {
  name     = "RateLimitRule"
  priority = 3
  
  action {
    block {}
  }
  
  statement {
    rate_based_statement {
      limit              = 2000
      aggregate_key_type = "IP"
    }
  }
}
```

## Monitoring Setup

### CloudWatch Dashboards

Access the created dashboard:
1. Go to CloudWatch Console
2. Navigate to Dashboards
3. Open `{project-name}-{environment}-security`

### GuardDuty Configuration

1. Access GuardDuty Console
2. Review Findings
3. Configure Notifications:
   - Set up SNS subscriptions
   - Configure email alerts
4. Tune Detection:
   - Review and adjust threat intelligence
   - Configure trusted IP lists

### Security Hub Setup

1. Access Security Hub Console
2. Enable Standards:
   - AWS Foundational Security Standard
   - PCI DSS (if applicable)
   - CIS AWS Foundations Benchmark
3. Review Findings
4. Configure Integrations

## Application Deployment

### Container Image Preparation

```bash
# Build your application image
docker build -t your-app:latest .

# Tag for ECR
docker tag your-app:latest 123456789012.dkr.ecr.us-west-2.amazonaws.com/your-app:latest

# Push to ECR
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.us-west-2.amazonaws.com
docker push 123456789012.dkr.ecr.us-west-2.amazonaws.com/your-app:latest
```

### Update ECS Service

```bash
# Update the app_image variable in your .tfvars file
app_image = "123456789012.dkr.ecr.us-west-2.amazonaws.com/your-app:latest"

# Apply the changes
terraform apply -var-file="dev.tfvars"
```

## Troubleshooting

### Common Issues

1. Backend Bucket Already Exists
   ```bash
   # Use a unique bucket name
   # Edit setup-backend.sh and change BUCKET_NAME
   ```

2. Insufficient Permissions
   ```bash
   # Verify AWS credentials
   aws sts get-caller-identity
   
   # Check IAM permissions
   aws iam get-user
   ```

3. Resource Limits
   ```bash
   # Check service quotas
   aws service-quotas list-service-quotas --service-code ec2
   ```

4. State Lock Issues
   ```bash
   # Force unlock if needed (use carefully)
   terraform force-unlock <lock-id>
   ```

### Validation Commands

```bash
# Validate Terraform configuration
terraform validate

# Check formatting
terraform fmt -check

# Security scan (if using tfsec)
tfsec .

# Plan without applying
terraform plan -var-file="dev.tfvars"
```

### Logs and Debugging

```bash
# Enable Terraform debug logging
export TF_LOG=DEBUG
terraform apply -var-file="dev.tfvars"

# Check CloudWatch logs
aws logs describe-log-groups
aws logs get-log-events --log-group-name "/ecs/fintech-zerotrust-dev"

# Check VPC Flow Logs
aws logs get-log-events --log-group-name "/aws/vpc/flowlogs/fintech-zerotrust-dev"
```

## Maintenance and Updates

### Regular Tasks

1. Update Terraform Modules
   ```bash
   # Update provider versions
   terraform init -upgrade
   ```

2. Review Security Findings
   - Check GuardDuty findings weekly
   - Review Security Hub compliance monthly
   - Update WAF rules as needed

3. Rotate Secrets
   ```bash
   # Rotate database passwords
   aws secretsmanager rotate-secret --secret-id fintech-zerotrust/dev/db-password
   ```

4. Update Container Images
   ```bash
   # Regular security updates
   docker pull nginx:latest
   # Rebuild and redeploy application
   ```

### Backup and Recovery

1. Database Backups
   - Automated daily backups enabled
   - Point-in-time recovery available
   - Cross-region backup replication (production)

2. Infrastructure Backup
   - Terraform state stored in S3 with versioning
   - Infrastructure can be recreated from code
   - Configuration stored in version control

### Scaling Considerations

1. Horizontal Scaling
   ```hcl
   # Increase desired count
   desired_count = 5
   ```

2. Vertical Scaling
   ```hcl
   # Increase resources
   app_cpu    = 2048
   app_memory = 4096
   ```

3. Database Scaling
   ```hcl
   # Upgrade instance class
   db_instance_class = "db.r5.xlarge"
   ```

## Cost Management

### Cost Optimization Tips

1. Use Appropriate Instance Sizes
   - Start small and scale up
   - Monitor utilization metrics

2. Implement Auto-Scaling
   - Scale down during off-hours
   - Use target tracking policies

3. Reserved Instances
   - Purchase RIs for production workloads
   - Use Savings Plans for compute

4. Storage Optimization
   - Use appropriate storage classes
   - Implement lifecycle policies

### Cost Monitoring

```bash
# Check current costs
aws ce get-cost-and-usage --time-period Start=2024-01-01,End=2024-01-31 --granularity MONTHLY --metrics BlendedCost

# Set up billing alerts
aws budgets create-budget --account-id 123456789012 --budget file://budget.json
```

## Security Hardening

### Additional Security Measures

1. Enable AWS Config Rules
2. Implement AWS Systems Manager Session Manager
3. Configure AWS Inspector for vulnerability scanning
4. Set up AWS Macie for data classification
5. Implement AWS Secrets Manager rotation

### Compliance Validation

1. Run AWS Config Compliance Checks
2. Perform Regular Security Assessments
3. Implement Penetration Testing
4. Maintain Security Documentation

This deployment guide provides a comprehensive approach to implementing the Zero Trust Architecture. Follow each step carefully and customize the configuration based on your specific requirements.