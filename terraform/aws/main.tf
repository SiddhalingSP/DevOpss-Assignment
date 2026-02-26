# ============================================
# AWS Root Configuration
# ============================================
# This is the entry point. It wires up all modules.
#
# Usage:
#   cd terraform/aws
#   terraform init
#   terraform plan  -var-file=environments/dev/dev.tfvars
#   terraform apply -var-file=environments/dev/dev.tfvars
# ============================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote backend — update bucket/table names after running state/main.tf
  backend "s3" {
    bucket         = "devops-assignment-tf-state"
    key            = "aws/terraform.tfstate"        # overridden per-env via -backend-config
    region         = "us-east-1"
    dynamodb_table = "devops-assignment-tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# --- Variables ---
variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "devops-assignment"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "backend_cpu" {
  type    = number
  default = 256
}

variable "backend_memory" {
  type    = number
  default = 512
}

variable "backend_desired_count" {
  type    = number
  default = 1
}

variable "frontend_cpu" {
  type    = number
  default = 256
}

variable "frontend_memory" {
  type    = number
  default = 512
}

variable "frontend_desired_count" {
  type    = number
  default = 1
}

variable "enable_autoscaling" {
  type    = bool
  default = false
}

variable "min_capacity" {
  type    = number
  default = 1
}

variable "max_capacity" {
  type    = number
  default = 4
}

# --- Module: Networking ---
module "networking" {
  source = "./modules/networking"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
}

# --- Module: Compute ---
module "compute" {
  source = "./modules/compute"

  project_name = var.project_name
  environment  = var.environment

  # From networking module
  private_subnet_ids         = module.networking.private_subnet_ids
  backend_security_group_id  = module.networking.backend_security_group_id
  frontend_security_group_id = module.networking.frontend_security_group_id
  backend_target_group_arn   = module.networking.backend_target_group_arn
  frontend_target_group_arn  = module.networking.frontend_target_group_arn

  # Compute sizing
  backend_cpu            = var.backend_cpu
  backend_memory         = var.backend_memory
  backend_desired_count  = var.backend_desired_count
  frontend_cpu           = var.frontend_cpu
  frontend_memory        = var.frontend_memory
  frontend_desired_count = var.frontend_desired_count

  # Auto-scaling
  enable_autoscaling = var.enable_autoscaling
  min_capacity       = var.min_capacity
  max_capacity       = var.max_capacity
}

# --- Outputs ---
output "alb_url" {
  description = "URL of the Application Load Balancer"
  value       = "http://${module.networking.alb_dns_name}"
}

output "backend_ecr_url" {
  description = "ECR URL for backend images"
  value       = module.compute.backend_ecr_repository_url
}

output "frontend_ecr_url" {
  description = "ECR URL for frontend images"
  value       = module.compute.frontend_ecr_repository_url
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.compute.ecs_cluster_name
}
