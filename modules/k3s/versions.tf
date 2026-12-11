terraform {
  required_version = ">= 1.8"

  required_providers {
    ssh = {
      source  = "loafoe/ssh"
      version = ">= 2.9"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9"
    }
  }
}
