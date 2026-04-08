# 1. Create a dedicated Service Account for GKE nodes 
resource "google_service_account" "gke_sa" {
  account_id   = "gke-nodes-sa"
  display_name = "GKE Nodes Service Account"
}

# 2. Assign the necessary roles to the Service Account
resource "google_project_iam_member" "gke_sa_roles" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/artifactregistry.reader", # Allows nodes to pull private images if needed
  ])
  project = var.project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.gke_sa.email}"
}

# 3. GKE Module call
module "gke" {
  source                     = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version                    = "~> 30.0"
  project_id                 = var.project_id
  name                       = "private-cluster"
  regional                   = false
  region                     = var.region
  zones                      = [var.zone]
  network                    = module.vpc.network_name
  subnetwork                 = module.vpc.subnets_names[0]
  ip_range_pods              = "pods-range"
  ip_range_services          = "services-range"
  
  # Security: Use the custom service account created above
  service_account            = google_service_account.gke_sa.email
  create_service_account     = false

  # Requirement: Private Cluster
  enable_private_endpoint    = true
  enable_private_nodes       = true
  master_ipv4_cidr_block     = "172.16.0.0/28"

  # Requirement: Acess only from Bastion Host
  master_authorized_networks = [
    {
      cidr_block   = "10.0.1.0/24"
      display_name = "bastion-subnet"
    }
  ]

  node_pools = [
    {
      name         = "main-pool"
      machine_type = "e2-medium"
      auto_repair  = true
      auto_upgrade = true
    }
  ]

  # Module default is true; disable so terraform destroy / replacement is allowed
  deletion_protection = false

  # Ensure IAM roles are active before the cluster is created
  depends_on = [google_project_iam_member.gke_sa_roles]
}