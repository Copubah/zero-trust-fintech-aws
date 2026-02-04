# Development Environment Variables

# General Configuration
aws_region   = "us-west-2"
project_name = "fintech-zerotrust"

# Network Configuration
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
db_subnet_cidrs      = ["10.0.100.0/24", "10.0.200.0/24"]

# Database Configuration (smaller for dev)
db_instance_class    = "db.t3.micro"
db_allocated_storage = 20
db_name              = "fintechapp"
db_username          = "dbadmin"

# Application Configuration (smaller for dev)
app_image     = "nginx:latest"
app_port      = 80
app_cpu       = 256
app_memory    = 512
desired_count = 1

# Logging Configuration (shorter retention for dev)
log_retention_days = 7