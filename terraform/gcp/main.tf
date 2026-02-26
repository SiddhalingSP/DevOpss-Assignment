# ============================================
# GCP Root Configuration
# ============================================
# This is the entry point. It wires up all modules.
#
# Usage:
#   cd terraform/gcp
#   terraform init
#   terraform plan  -var-file=environments/dev/dev.tfvars
#   terraform apply -var-file=environments/dev/dev.tfvars
# ============================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # Remote backend — update bucket name after running state/main.tf
  backend "gcs" {
    bucket = "devops-assignment-tf-state-gcp"
    prefix = "gcp/terraform/state"   # overridden per-env via -backend-config
  }
}

provider "google" {
  project = var.project_id
  region  = var.region

  default_labels = {
    project     = var.project_name
    environment = var.environment
    managedby   = "terraform"
  }
}

# --- Variables ---
variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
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

variable "subnet_cidr" {
  description = "CIDR for subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "connector_cidr" {
  description = "CIDR for VPC connector"
  type        = string
  default     = "10.8.0.0/28"
}

variable "backend_cpu" {
  type    = string
  default = "1"
}

variable "backend_memory" {
  type    = string
  default = "512Mi"
}

variable "backend_min_instances" {
  type    = number
  default = 0
}

variable "backend_max_instances" {
  type    = number
  default = 2
}

variable "frontend_cpu" {
  type    = string
  default = "1"
}

variable "frontend_memory" {
  type    = string
  default = "512Mi"
}

variable "frontend_min_instances" {
  type    = number
  default = 0
}

variable "frontend_max_instances" {
  type    = number
  default = 2
}

# --- Module: Networking ---
module "networking" {
  source = "./modules/networking"

  project_id     = var.project_id
  project_name   = var.project_name
  environment    = var.environment
  region         = var.region
  subnet_cidr    = var.subnet_cidr
  connector_cidr = var.connector_cidr
}

# --- Module: Compute ---
module "compute" {
  source = "./modules/compute"

  project_id   = var.project_id
  project_name = var.project_name
  environment  = var.environment
  region       = var.region

  # From networking module
  vpc_connector_id = module.networking.vpc_connector_id

  # Backend resources
  backend_cpu           = var.backend_cpu
  backend_memory        = var.backend_memory
  backend_min_instances = var.backend_min_instances
  backend_max_instances = var.backend_max_instances

  # Frontend resources
  frontend_cpu           = var.frontend_cpu
  frontend_memory        = var.frontend_memory
  frontend_min_instances = var.frontend_min_instances
  frontend_max_instances = var.frontend_max_instances
}

# --- Outputs ---
output "backend_url" {
  description = "URL of the backend Cloud Run service"
  value       = module.compute.backend_url
}

output "frontend_url" {
  description = "URL of the frontend Cloud Run service"
  value       = module.compute.frontend_url
}

output "artifact_registry_url" {
  description = "Artifact Registry URL for Docker images"
  value       = module.compute.artifact_registry_url
}
