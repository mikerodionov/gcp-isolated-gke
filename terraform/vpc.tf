# 1. VPC and Subnets Configuration
module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "~> 9.0"

  project_id   = var.project_id
  network_name = "gke-vpc"
  routing_mode = "REGIONAL"

  # Update this block in your vpc.tf
  subnets = [
    {
      subnet_name           = "gke-subnet"
      subnet_ip             = "10.0.1.0/24"
      subnet_region         = var.region
      subnet_private_access = "true"
    }
  ]

  secondary_ranges = {
    "gke-subnet" = [
      {
        range_name    = "pods-range"
        ip_cidr_range = "10.10.0.0/16"
      },
      {
        range_name    = "services-range"
        ip_cidr_range = "10.20.0.0/16"
      }
    ]
  }
}

# 2. Cloud Router - Required for Cloud NAT
resource "google_compute_router" "router" {
  name    = "gke-router"
  network = module.vpc.network_name
  region  = var.region
}

# 3. Cloud NAT - Provides internet connectivity to private nodes
resource "google_compute_router_nat" "nat" {
  name                   = "gke-nat"
  router                 = google_compute_router.router.name
  region                 = var.region
  nat_ip_allocate_option = "AUTO_ONLY"

  # CRITICAL: This allows both the primary subnet (Nodes) 
  # and secondary ranges (Pods/Services) to access the internet.
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
