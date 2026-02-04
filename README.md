# Zero Trust Fintech Architecture on AWS

## Overview
This repository contains Terraform Infrastructure as Code (IaC) for deploying a Zero Trust Architecture on AWS designed for fintech-grade web applications.

## Zero Trust Principles Implementation

### 1. Never Trust, Always Verify
- All network traffic is encrypted and authenticated
- Every request goes through identity verification
- No implicit trust between services

### 2. Identity-Based Access
- AWS Cognito for user authentication with MFA
- IAM roles for service-to-service communication
- Fine-grained permissions per service

### 3. Least Privilege
- Minimal IAM permissions per role
- Security groups with specific port/protocol rules
- Network ACLs for additional layer of defense

### 4. Continuous Monitoring
- CloudTrail for API logging
- VPC Flow Logs for network monitoring
- GuardDuty for threat detection
- Security Hub for centralized security findings

### 5. No Implicit Network Trust
- All services in private subnets
- VPC endpoints for AWS service communication
- WAF protection at application layer
- Network segmentation with security groups

## Architecture Components

### High-Level AWS Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                           Internet                               │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                    CloudFront CDN                               │
│                 (Optional - Future)                             │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                      WAF v2                                     │
│              (Application Protection)                           │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                Public Subnets (AZ-a, AZ-b)                     │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │            Application Load Balancer                    │    │
│  │              (HTTPS Only)                               │    │
│  └─────────────────────┬───────────────────────────────────┘    │
└──────────────────────┬─┴───────────────────────────────────────┘
                       │
┌──────────────────────▼─────────────────────────────────────────┐
│               Private Subnets (AZ-a, AZ-b)                     │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                ECS Fargate Tasks                        │    │
│  │            (Application Containers)                     │    │
│  └─────────────────────┬───────────────────────────────────┘    │
│                        │                                        │
│  ┌─────────────────────▼───────────────────────────────────┐    │
│  │                 VPC Endpoints                           │    │
│  │         (S3, DynamoDB, CloudWatch)                     │    │
│  └─────────────────────────────────────────────────────────┘    │
└──────────────────────┬─────────────────────────────────────────┘
                       │
┌──────────────────────▼─────────────────────────────────────────┐
│              Database Subnets (AZ-a, AZ-b)                     │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │              RDS PostgreSQL                             │    │
│  │           (Encrypted at Rest)                           │    │
│  └─────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                    Security & Monitoring                        │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │  GuardDuty  │ │Security Hub │ │ AWS Config  │ │ CloudTrail  ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │   Cognito   │ │     KMS     │ │   Lambda    │ │EventBridge  ││
│  │    (MFA)    │ │(Encryption) │ │(Auto-Resp.) │ │  (Events)   ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

### Network Flow Description

Traffic Flow:
1. External Traffic: Internet to WAF to ALB (Public Subnet)
2. Application Layer: ALB to ECS Fargate (Private Subnet)
3. Data Layer: ECS to RDS PostgreSQL (Database Subnet)
4. AWS Services: ECS to VPC Endpoints to AWS Services
5. Monitoring: All layers to CloudWatch/CloudTrail to S3

Security Layers:
- Perimeter: WAF with managed rule sets
- Network: Security Groups + NACLs + VPC Flow Logs
- Application: ECS with IAM roles + Cognito authentication
- Data: RDS encryption + Secrets Manager + Database logs
- Monitoring: GuardDuty + Security Hub + Config + CloudTrail

## Project Structure

```
zero-trust-architecture/
├── README.md                           # This file
├── ARCHITECTURE.md                     # Detailed architecture documentation
├── DEPLOYMENT_GUIDE.md                 # Step-by-step deployment guide
├── .gitignore                         # Git ignore rules
├── terraform/
│   ├── main.tf                        # Root module configuration
│   ├── variables.tf                   # Root module variables
│   ├── outputs.tf                     # Root module outputs
│   ├── modules/                       # Reusable Terraform modules
│   │   ├── vpc/                       # VPC and networking
│   │   ├── security/                  # Security groups, IAM, KMS
│   │   ├── identity/                  # Cognito and identity management
│   │   ├── data/                      # RDS and data storage
│   │   ├── compute/                   # ECS, ALB, and compute resources
│   │   ├── logging/                   # CloudTrail, VPC Flow Logs
│   │   ├── threat_detection/          # GuardDuty, Security Hub, Config
│   │   └── automation/                # Lambda, EventBridge automation
│   ├── environments/                  # Environment-specific configurations
│   │   ├── dev/                       # Development environment
│   │   ├── staging/                   # Staging environment
│   │   └── prod/                      # Production environment
│   └── scripts/                       # Deployment and setup scripts
│       ├── setup-backend.sh           # Backend infrastructure setup
│       └── deploy.sh                  # Automated deployment script
```

## Zero Trust Enforcement by Layer

### Network Layer
- VPC with isolated subnets
- NACLs for subnet-level filtering
- Security groups for instance-level filtering
- VPC Flow Logs for traffic monitoring

### Application Layer
- WAF rules for application protection
- ALB with SSL termination
- ECS with IAM roles for tasks
- Secrets Manager for application secrets

### Data Layer
- RDS with encryption at rest (KMS)
- Encryption in transit (SSL/TLS)
- Database subnet group isolation
- IAM database authentication

### Identity Layer
- Cognito User Pools with MFA
- IAM roles with least privilege
- Temporary credentials via STS
- API Gateway with Cognito authorizers

## Logging and Threat Detection

### Logging Stack
- CloudTrail: API calls and management events
- VPC Flow Logs: Network traffic patterns
- Application Logs: ECS container logs to CloudWatch
- Database Logs: RDS query logs and error logs

### Threat Detection
- GuardDuty: ML-based threat detection
- Security Hub: Centralized security findings
- AWS Config: Configuration compliance monitoring
- EventBridge: Event-driven security responses

### Auto-Remediation
- Lambda Functions: Automated response to security events
- EventBridge Rules: Trigger remediation based on findings
- SNS: Alert notifications to security team
- Systems Manager: Automated patching and compliance

## Deployment Instructions

1. Prerequisites
   ```bash
   # Install Terraform
   curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
   sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
   sudo apt-get update && sudo apt-get install terraform
   
   # Configure AWS CLI
   aws configure
   ```

2. Initialize Backend
   ```bash
   cd terraform/environments/dev
   terraform init
   ```

3. Plan and Apply
   ```bash
   terraform plan -var-file="dev.tfvars"
   terraform apply -var-file="dev.tfvars"
   ```

## Security Best Practices Implemented

- All data encrypted at rest and in transit
- No hardcoded secrets (using Secrets Manager)
- IAM roles instead of access keys
- MFA enforcement for all users
- Regular security assessments via AWS Config
- Automated threat response via Lambda
- Network segmentation and micro-segmentation
- Zero trust network access (ZTNA) principles

## Compliance Features

- SOC 2 Type II ready logging
- PCI DSS compliance features
- GDPR data protection controls
- Audit trail for all access and changes
- Data residency controls
- Encryption key management via KMS