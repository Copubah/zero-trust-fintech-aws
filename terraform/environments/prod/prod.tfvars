# Production Environment Variables

# General Configuration
aws_region   = "us-west-2"
project_name = "fintech-zerotrust"

# Network Configuration
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.20.0/24"]
db_subnet_cidrs      = ["10.2.100.0/24", "10.2.200.0/24"]

# Database Configuration (large for production)
db_instance_class    = "db.r5.large"
db_allocated_storage = 100
db_name              = "fintechapp"
db_username          = "dbadmin"

# Application Configuration (large for production)
app_image     = "your-app:latest"
app_port      = 80
app_cpu       = 1024
app_memory    = 2048
desired_count = 3

# Logging Configuration (long retention for production)
log_retention_days = 90