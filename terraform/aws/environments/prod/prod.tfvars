# ============================================
# AWS PROD Environment
# ============================================
# Full resources, auto-scaling enabled, high availability
# Usage: terraform apply -var-file=environments/prod/prod.tfvars

environment = "prod"
region      = "us-east-1"
vpc_cidr    = "10.2.0.0/16"

# --- Backend (large) ---
backend_cpu           = 1024
backend_memory        = 2048
backend_desired_count = 2

# --- Frontend (large) ---
frontend_cpu           = 512
frontend_memory        = 1024
frontend_desired_count = 2

# --- Auto-scaling enabled ---
enable_autoscaling = true
min_capacity       = 2
max_capacity       = 10
