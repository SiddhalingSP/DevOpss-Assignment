# ============================================
# GCP Networking Module
# ============================================
# Creates: VPC, Subnet, Cloud NAT, VPC Connector (for Cloud Run)

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

# --- VPC Network ---
resource "google_compute_network" "main" {
  name                    = "${var.project_name}-${var.environment}-vpc"
  auto_create_subnetworks = false
  project                 = var.project_id
}

# --- Subnet ---
resource "google_compute_subnetwork" "main" {
  name          = "${var.project_name}-${var.environment}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.main.id
  project       = var.project_id

  # Enable private Google access (Cloud Run can reach Google APIs)
  private_ip_google_access = true
}

# --- Cloud Router (needed for Cloud NAT) ---
resource "google_compute_router" "main" {
  name    = "${var.project_name}-${var.environment}-router"
  region  = var.region
  network = google_compute_network.main.id
  project = var.project_id
}

# --- Cloud NAT (allows private resources to access internet) ---
resource "google_compute_router_nat" "main" {
  name                               = "${var.project_name}-${var.environment}-nat"
  router                             = google_compute_router.main.name
  region                             = var.region
  project                            = var.project_id
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# --- VPC Access Connector (connects Cloud Run to VPC) ---
resource "google_vpc_access_connector" "main" {
  name          = "${var.project_name}-${var.environment}-conn"
  region        = var.region
  project       = var.project_id
  ip_cidr_range = var.connector_cidr
  network       = google_compute_network.main.name

  min_instances = 2
  max_instances = var.environment == "prod" ? 10 : 3
}

# --- Firewall: Allow internal traffic ---
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.project_name}-${var.environment}-allow-internal"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.subnet_cidr]
}

# --- Firewall: Deny all ingress by default ---
resource "google_compute_firewall" "deny_all_ingress" {
  name     = "${var.project_name}-${var.environment}-deny-ingress"
  network  = google_compute_network.main.name
  project  = var.project_id
  priority = 65534

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]
}
