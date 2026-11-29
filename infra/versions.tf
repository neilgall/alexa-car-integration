terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  # Local state, deliberately. It holds the device private key, so keep it
  # on this machine only and never commit it (see .gitignore).
}

provider "aws" {
  region = var.region
}
