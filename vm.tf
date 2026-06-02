# ── Public IP ────────────────────────────────────────────────────────────────

resource "google_compute_address" "main" {
  name   = "${var.project_name}-ip"
  region = var.region
}

# ── VM (e2-micro is free-tier eligible) ──────────────────────────────────────

resource "google_compute_instance" "main" {
  name         = "${var.project_name}-vm"
  machine_type = var.machine_type
  zone         = "us-east1-c"

  tags = ["zemation", "terraform-managed"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 30
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main.id

    access_config {
      nat_ip = google_compute_address.main.address
    }
  }

  metadata = {
    ssh-keys  = "${var.ssh_user}:${file(var.ssh_public_key_path)}"
    user-data = templatefile("${path.module}/cloud-init.yaml", {
      sysinfo_version = var.sysinfo_version
    })
  }

  service_account {
    email  = google_service_account.main.email
    scopes = ["cloud-platform"]
  }

  labels = {
    project     = var.project_name
    managed-by  = "terraform"
  }
}
