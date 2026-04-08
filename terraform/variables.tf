variable "project_id" {
  description = "The GCP Project ID where resources will be deployed"
  type        = string
}

variable "region" {
  description = "The region for the VPC and GKE cluster"
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "The specific zone for the GKE zonal cluster and Bastion VM"
  type        = string
  default     = "europe-west1-b"
}

variable "bastion_machine_type" {
  description = "Machine type for the bastion host"
  type        = string
  default     = "e2-micro"
}

variable "bastion_ssh_source_ranges" {
  description = "CIDR ranges allowed to SSH into the bastion host"
  type        = list(string)

  validation {
    condition = (
      length(var.bastion_ssh_source_ranges) > 0 &&
      alltrue([
        for cidr in var.bastion_ssh_source_ranges :
        can(cidrhost(cidr, 0)) && cidr != "0.0.0.0/0"
      ])
    )
    error_message = "bastion_ssh_source_ranges must contain valid CIDRs and must not include 0.0.0.0/0. Use your public IP in /32 format."
  }
}