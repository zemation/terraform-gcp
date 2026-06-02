output "instance_id" {
  description = "GCP instance ID"
  value       = google_compute_instance.main.id
}

output "public_ip" {
  description = "Public IP address of the VM"
  value       = google_compute_address.main.address
}

output "instance_name" {
  description = "Name of the compute instance"
  value       = google_compute_instance.main.name
}

output "region" {
  description = "Region the instance is deployed in"
  value       = var.region
}

output "ssh_command" {
  description = "Ready-to-use SSH command"
  value       = "ssh ${var.ssh_user}@${google_compute_address.main.address}"
}

output "service_account_email" {
  description = "Email of the service account attached to the VM"
  value       = google_service_account.main.email
}
