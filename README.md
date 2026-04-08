# GCP Isolated GKE Cluster

This project implements a secure, private Google Kubernetes Engine (GKE) zonal cluster with a Bastion Host for administration and Cloud NAT for external API connectivity.

## Project Goal

To design and deploy a hardened cloud environment where the GKE control plane and nodes remain private, exposing only specific applications through a controlled Load Balancer.

## Architecture Highlights
- **Private GKE Standard Cluster**: No public IPs on nodes or the API endpoint.
- **Bastion Host**: The single point of entry for cluster management.
- **Cloud NAT**: Enables private nodes to access internet resources securely.
- **Infrastructure as Code**: Fully provisioned via Terraform.

## Detailed Docmuentation
- [Technical Guide EN](./docs/tech_guide_en.md) - Detailed documentation in English
- [Technical Guide ES](./docs/tech_guide_es.md) - Detailed documentation in Spanish