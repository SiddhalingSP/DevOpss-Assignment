# ============================================
# GCP Compute Module — Variables
# ============================================

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "vpc_connector_id" {
  description = "VPC Access Connector ID"
  type        = string
}

# --- Backend resources ---
variable "backend_cpu" {
  description = "CPU for backend containers (e.g., '1' = 1 vCPU)"
  type        = string
  default     = "1"
}

variable "backend_memory" {
  description = "Memory for backend containers (e.g., '512Mi')"
  type        = string
  default     = "512Mi"
}

variable "backend_min_instances" {
  description = "Minimum backend instances"
  type        = number
  default     = 0
}

variable "backend_max_instances" {
  description = "Maximum backend instances"
  type        = number
  default     = 2
}

# --- Frontend resources ---
variable "frontend_cpu" {
  description = "CPU for frontend containers"
  type        = string
  default     = "1"
}

variable "frontend_memory" {
  description = "Memory for frontend containers"
  type        = string
  default     = "512Mi"
}

variable "frontend_min_instances" {
  description = "Minimum frontend instances"
  type        = number
  default     = 0
}

variable "frontend_max_instances" {
  description = "Maximum frontend instances"
  type        = number
  default     = 2
}
