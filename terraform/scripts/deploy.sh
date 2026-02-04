#!/bin/bash

# Deployment script for Zero Trust Architecture
# Usage: ./deploy.sh <environment> [plan|apply|destroy]

set -e

# Check arguments
if [ $# -lt 1 ]; then
    echo "Usage: $0 <environment> [plan|apply|destroy]"
    echo "Environments: dev, staging, prod"
    exit 1
fi

ENVIRONMENT=$1
ACTION=${2:-plan}

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|prod)$ ]]; then
    echo "Error: Environment must be dev, staging, or prod"
    exit 1
fi

# Validate action
if [[ ! "$ACTION" =~ ^(plan|apply|destroy)$ ]]; then
    echo "Error: Action must be plan, apply, or destroy"
    exit 1
fi

# Set working directory
WORK_DIR="terraform/environments/$ENVIRONMENT"

if [ ! -d "$WORK_DIR" ]; then
    echo "Error: Environment directory $WORK_DIR does not exist"
    exit 1
fi

echo "Deploying Zero Trust Architecture to $ENVIRONMENT environment..."
echo "Action: $ACTION"
echo ""

cd "$WORK_DIR"

# Initialize Terraform if needed
if [ ! -d ".terraform" ]; then
    echo "Initializing Terraform..."
    terraform init -backend-config=backend.conf
fi

# Run the specified action
case $ACTION in
    plan)
        echo "Running Terraform plan..."
        terraform plan -var-file="${ENVIRONMENT}.tfvars" -out="${ENVIRONMENT}.tfplan"
        ;;
    apply)
        echo "Running Terraform apply..."
        if [ -f "${ENVIRONMENT}.tfplan" ]; then
            terraform apply "${ENVIRONMENT}.tfplan"
        else
            terraform apply -var-file="${ENVIRONMENT}.tfvars" -auto-approve
        fi
        ;;
    destroy)
        echo "Running Terraform destroy..."
        echo "WARNING: This will destroy all resources in the $ENVIRONMENT environment!"
        read -p "Are you sure? (yes/no): " confirm
        if [ "$confirm" = "yes" ]; then
            terraform destroy -var-file="${ENVIRONMENT}.tfvars" -auto-approve
        else
            echo "Destroy cancelled."
            exit 0
        fi
        ;;
esac

echo ""
echo "Deployment complete!"

# Show outputs if apply was successful
if [ "$ACTION" = "apply" ]; then
    echo ""
    echo "Infrastructure outputs:"
    terraform output
fi