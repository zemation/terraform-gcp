#!/usr/bin/env bash
# bootstrap.sh — create the GCS bucket for Terraform remote state
# Run this ONCE before `terraform init`
# Mirrors bootstrap scripts in terraform-aws and terraform-azure repos

set -euo pipefail

PROJECT_ID="${1:-}"
BUCKET_NAME="zemation-tfstate"
REGION="us-east1"

if [[ -z "$PROJECT_ID" ]]; then
  echo "Usage: ./bootstrap.sh <your-gcp-project-id>"
  exit 1
fi

echo "Creating GCS bucket: gs://${BUCKET_NAME} in project ${PROJECT_ID}..."

gcloud storage buckets create "gs://${BUCKET_NAME}" \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --uniform-bucket-level-access

# Enable versioning so you can recover previous state files
gcloud storage buckets update "gs://${BUCKET_NAME}" \
  --versioning

echo ""
echo "Done. GCS bucket gs://${BUCKET_NAME} is ready."
echo "GCS provides native state locking — no separate resource needed."
echo ""
echo "Next steps:"
echo "  cp terraform.tfvars.example terraform.tfvars"
echo "  # Edit terraform.tfvars with your values"
echo "  terraform init"
echo "  terraform plan"
echo "  terraform apply"
