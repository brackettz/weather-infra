terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}

variable "hcloud_token" {
  type      = string
  sensitive = true
}

provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_ssh_key" "lab" {
  name       = "lab-key"
  public_key = file(".ssh/lab.pub")
}

variable "my_ip" {
  type    = string
  default = "DEINE_IP"
}

resource "hcloud_firewall" "lab" {
  name = "lab-fw"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["${var.my_ip}/32"]
  }

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["0.0.0.0/0", "::/0"]
  }

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}


resource "hcloud_server" "k3s" {
  name         = "lab-k3s"
  server_type  = "cx23"
  location     = "nbg1"
  image        = "ubuntu-24.04"
  ssh_keys     = [hcloud_ssh_key.lab.id]
  firewall_ids = [hcloud_firewall.lab.id]

  user_data = <<-EOT
    #cloud-config
    runcmd:
      - curl -sfL https://get.k3s.io | sh -
  EOT
}

output "ip" {
  value = hcloud_server.k3s.ipv4_address
}
