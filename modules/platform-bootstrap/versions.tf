terraform {
  required_version = ">= 1.8"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 3.3"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 3.6"
    }
    github = {
      source  = "integrations/github"
      version = ">= 6.13"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.4"
    }
  }
}
