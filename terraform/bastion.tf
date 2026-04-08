# Bastion Host Instance
resource "google_compute_instance" "bastion" {
  name         = "bastion-host"
  machine_type = var.bastion_machine_type
  zone         = var.zone

  tags = ["bastion"] # Used for firewall rules

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network    = module.vpc.network_name
    subnetwork = module.vpc.subnets_names[0]

    access_config {
      # This block assigns a Public IP
    }
  }

  # Startup script to install GKE management tools
  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update
    apt-get install -y google-cloud-sdk-gke-gcloud-auth-plugin kubectl
  EOT

  service_account {
    scopes = ["cloud-platform"]
  }
}

# Firewall rule to allow SSH to the Bastion
resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh-bastion"
  network = module.vpc.network_name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.bastion_ssh_source_ranges
  target_tags   = ["bastion"]
}