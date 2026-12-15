terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket  = "statebucket-herbertech-dev"
    key     = "terraform-aws-project-scalecentric/terraform.tfstate"
    region  = "eu-west-3"
    encrypt = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
