# ── Service Account ───────────────────────────────────────────────────────────
# Mirrors: aws_iam_role + aws_iam_instance_profile (AWS)
#          azurerm_user_assigned_identity (Azure)

resource "google_service_account" "main" {
  account_id   = "${var.project_name}-sa"
  display_name = "${var.project_name} Service Account"
  description  = "Service account for ${var.project_name} VM — managed by Terraform"
}

# No roles attached by default — extend here as needed
# Example: grant read access to GCS
# resource "google_project_iam_member" "storage_viewer" {
#   project = var.project_id
#   role    = "roles/storage.objectViewer"
#   member  = "serviceAccount:${google_service_account.main.email}"
# }
