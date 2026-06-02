# ── Firewall Rules ────────────────────────────────────────────────────────────
# Mirrors: aws_security_group (AWS)
#          azurerm_network_security_group (Azure)

# Allow SSH (22)
resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.project_name}-allow-ssh"
  network = google_compute_network.main.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["zemation"]
}

# Allow HTTP (80) and HTTPS (443)
resource "google_compute_firewall" "allow_web" {
  name    = "${var.project_name}-allow-web"
  network = google_compute_network.main.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["zemation"]
}

# Allow all egress (outbound)
resource "google_compute_firewall" "allow_egress" {
  name      = "${var.project_name}-allow-egress"
  network   = google_compute_network.main.name
  direction = "EGRESS"

  allow {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["zemation"]
}
