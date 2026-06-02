variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "project_name" {
  description = "Short name used to prefix all resources"
  type        = string
  default     = "zemation"
}

variable "region" {
  description = "GCP region — us-east1 has the free-tier e2-micro"
  type        = string
  default     = "us-east1"
}

variable "machine_type" {
  description = "Compute instance type — e2-micro is free-tier eligible"
  type        = string
  default     = "e2-micro"
}

variable "ssh_user" {
  description = "SSH username to configure on the instance"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key_path" {
  description = "Path to your local SSH public key file"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "sysinfo_version" {
  description = "Version of the sysinfo binary to install via cloud-init"
  type        = string
  default     = "v1.2.0"
}
