terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  /*
  Example production backend — intentionally omitted for this exercise.

  No AWS account is available for remote state. In a real deployment, uncomment
  and configure before running terraform init:

  backend "s3" {
    bucket         = "saaf-terraform-state"
    key            = "environments/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "saaf-terraform-locks"
  }
  */
}
