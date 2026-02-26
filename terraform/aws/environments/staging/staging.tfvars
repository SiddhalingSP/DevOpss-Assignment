# ============================================
# AWS STAGING Environment
# ============================================
# Mid-range resources, 2 instances, no auto-scaling
# Mirrors prod structure but smaller
# Usage: terraform apply -var-file=environments/staging/staging.tfvars

environment = "staging"
region      = "us-east-1"
vpc_cidr    = "10.1.0.0/16"

# --- Backend (medium) ---
backend_cpu           = 512
backend_memory        = 1024
backend_desired_count = 2

# --- Frontend (medium) ---
frontend_cpu           = 512
frontend_memory        = 1024
frontend_desired_count = 2

# --- No auto-scaling in staging ---
enable_autoscaling = false
