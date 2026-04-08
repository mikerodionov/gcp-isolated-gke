# GCP Isolated GKE Infrastructure

This repository contains the Infrastructure as Code (Terraform) and Kubernetes manifests required to deploy a hardened, private GKE environment as part of the Compute & Redes practical case.

## Prerequisites

- Google Cloud Project with Billing enabled.
- Terraform installed locally.
- GCloud CLI installed and authenticated.
    ```bash
    # Use Application Default Credentials (ADC) on your local machine, which Terraform uses to authenticate its requests to the Google Cloud API
    gcloud auth application-default login
    ```

## Deployment Steps

1. Project Setup

- Clone the repository.
- Create a terraform/terraform.tfvars file (this is ignored by Git for security).
- Add your specific project details (make sure to replace ["0.0.0.0/0"] to your IP for maximum security)

    ```Terraform
        project_id = "your-project-id"
        region     = "europe-west1"
        zone       = "europe-west1-b"
        bastion_ssh_source_ranges = ["0.0.0.0/0"]
    ```

2. Infrastructure Provisioning

    Navigate to the terraform/ directory and execute:

        ```Bash
        terraform init
        terraform plan
        terraform apply
        ```

    This will create the VPC, Cloud NAT, Bastion Host, and the Private GKE Standard Cluster.

3. Accessing the Private Cluster

Since the cluster is private, it only accepts management traffic from the Bastion Host.

- SSH into the Bastion:
    ```Bash
    gcloud compute ssh bastion-host --zone=europe-west1-b
    ```

- Configure Cluster Access:
    
    Inside the bastion, run:
    
    ```Bash
    gcloud container clusters get-credentials private-cluster --zone europe-west1-b --internal-ip
    ```

4. Application Deployment

Deploy the Hello World application:

```Bash
# 1) Download manifest
curl -L https://raw.githubusercontent.com/mikerodionov/gcp-isolated-gke/main/k8s/helloworld.yaml -o helloworld.yaml
# 2) Apply
kubectl apply -f helloworld.yaml
# 3) Watch external IP assignment
kubectl get svc helloworld-service -w
```

## Verify Deployment

- Network Isolation: Confirm that the GKE nodes showing they have no Public IPs.
- NAT Functionality: Check logs or a curl from a pod to verify internet access for APIs.
- Selective Exposure: Try to reach the application via the Load Balancer IP using web browser.

## Advanced Details

**Provider Configuration**: Ensure your main.tf explicitly defines the google provider and links it to the project_id variable. This prevents Terraform from trying to deploy to a default project that might not have the correct permissions.

**State Management**: For a simple demo you can use a local terraform.tfstate, in a production environment, you would use a GCS Backend (Google Cloud Storage) with state locking to allow for team collaboration.

**Security Groups**: When configuring the master_authorized_networks_config, ensure you are using the internal IP of the Bastion. Using the external IP would require the traffic to leave the Google network, which contradicts the "Maximum Security" requirement of the assignment.