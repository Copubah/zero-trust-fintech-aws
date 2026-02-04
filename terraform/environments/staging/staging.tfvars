# Staging Environment Variables

# General Configuration
aws_region   = "us-west-2"
project_name = "fintech-zerotrust"

# Network Configuration
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.20.0/24"]
db_subnet_cidrs      = ["10.1.100.0/24", "10.1.200.0/24"]

# Database Configuration (medium for staging)
db_instance_class    = "db.t3.small"
db_allocated_storage = 50
db_name              = "fintechapp"
db_username          = "dbadmin"

# Application Configuration (medium for staging)
app_image     = "nginx:latest"
app_port      = 80
app_cpu       = 512
app_memory    = 1024
desired_count = 2

# Logging Configuration (medium retention for staging)
log_retention_days = 14