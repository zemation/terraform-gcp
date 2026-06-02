# terraform-gcp

Terraform codebase for GCP — mirrors the structure of [terraform-aws](https://github.com/zemation/terraform-aws) and [terraform-azure](https://github.com/zemation/terraform-azure).

Provisions a single `e2-micro` VM (free-tier eligible) with cloud-init bootstrapping the [sysinfo](https://github.com/zemation/sysinfo) CLI tool.

## File Structure

```
terraform-gcp/
├── main.tf                   # Provider + VPC, subnet, router, NAT
├── vm.tf                     # Compute instance + public IP
├── iam.tf                    # Service account (extends with roles as needed)
├── security.tf               # Firewall rules (SSH, HTTP, HTTPS, egress)
├── variables.tf              # Input variables
├── outputs.tf                # Instance IP, SSH command, etc.
├── backend.tf                # Documentation — backend block lives in main.tf
├── cloud-init.yaml           # First-boot provisioning (installs sysinfo)
├── bootstrap.sh              # Creates GCS bucket for remote state
├── terraform.tfvars.example  # Safe example values — copy to terraform.tfvars
└── .gitignore
```

## AWS / Azure / GCP Mapping

| Concept         | AWS                          | Azure                          | GCP                              |
|-----------------|------------------------------|--------------------------------|----------------------------------|
| Network         | VPC                          | Virtual Network                | `google_compute_network`         |
| Subnet          | Subnet                       | Subnet                         | `google_compute_subnetwork`      |
| Routing         | Internet Gateway + Route Table | Implicit via Public IP        | Cloud Router + Cloud NAT         |
| Firewall        | Security Group               | NSG                            | `google_compute_firewall`        |
| VM              | EC2 (`t3.micro`)             | Linux VM                       | `google_compute_instance` (`e2-micro`) |
| Identity        | IAM Role + Instance Profile  | Managed Identity               | Service Account                  |
| Remote State    | S3 + DynamoDB                | Storage Account + Blob         | GCS (native locking built-in)    |

## Free Tier

`e2-micro` in `us-east1`, `us-west1`, or `us-central1` is free for up to 744 hours/month (one instance running 24/7). 30 GB standard persistent disk is also free.

## Prerequisites

- GCP account with a project created
- `gcloud` CLI installed and authenticated (`gcloud auth login`)
- `terraform` >= 1.5.0

## Usage

```bash
# 1. Create the GCS bucket for remote state (one-time)
./bootstrap.sh your-gcp-project-id

# 2. Configure your variables
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars — set project_id at minimum

# 3. Deploy
terraform init
terraform plan
terraform apply
```

## SSH

```bash
# Output after apply:
ssh ubuntu@<public_ip>

# Or use the ready-made command from outputs:
$(terraform output -raw ssh_command)
```

## Stop / Start (avoid costs if you go over free tier)

```bash
# Stop
gcloud compute instances stop zemation-vm --zone=us-east1-c

# Start
gcloud compute instances start zemation-vm --zone=us-east1-c
```

> **Note:** `us-east1-a` does not exist in this project. `us-east1-b` had no `e2-micro` capacity at time of deploy. Use `us-east1-c`.

## GCP-Specific Notes

**No separate state locking resource.** GCS provides native object locking — unlike AWS (which needs a DynamoDB table) or Azure (which needs a storage account). The `bootstrap.sh` script handles this with a single `gcloud storage buckets create` command.

**Cloud Router + NAT required for outbound internet.** GCP VMs on custom VPCs don't get outbound internet access by default unless you either assign a public IP or set up Cloud NAT. Both are handled here.

**Firewall rules use tags.** GCP firewalls apply to instances via network tags, not security group IDs. The VM is tagged `["zemation", "terraform-managed"]` and the firewall rules target the `zemation` tag.

**`e2-micro` is the free-tier instance.** The free tier covers 1 non-preemptible e2-micro instance per month in eligible regions (`us-east1`, `us-west1`, `us-central1`).# terraform-gcp
