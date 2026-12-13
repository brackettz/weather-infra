terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}
