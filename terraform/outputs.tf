output "bastion_public_ip" {
  description = "The public IP of the bastion host to connect via SSH"
  value       = google_compute_instance.bastion.network_interface[0].access_config[0].nat_ip
}

output "cluster_name" {
  description = "The name of the GKE cluster"
  value       = module.gke.name
}

output "kubernetes_endpoint" {
  description = "The internal IP of the GKE cluster master"
  value       = module.gke.endpoint
  sensitive   = true
}