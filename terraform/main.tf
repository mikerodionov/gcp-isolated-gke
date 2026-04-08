terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.0"
    }
  }
}

# Standard Provider
provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Beta Provider (Required by many GKE modules)
provider "google-beta" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# List of required APIs for this project
variable "gcp_service_list" {
  description = "The list of apis necessary for the project"
  type        = list(string)
  default = [
    "compute.googleapis.com",
    "container.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com"
  ]
}

# Enable services
resource "google_project_service" "gcp_services" {
  for_each = toset(var.gcp_service_list)
  project  = var.project_id
  service  = each.key

  disable_on_destroy = false
}