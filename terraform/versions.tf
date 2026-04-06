terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.46.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.35.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.17.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }

  # Remote backend using S3 for state storage and DynamoDB for locking.
  # The S3 bucket and DynamoDB table are created by the bootstrap module
  # (see modules/bootstrap/). Run bootstrap first if they don't exist yet.
  #
  # Uncomment the block below after bootstrapping:
  #
  # backend "s3" {
  #   bucket         = "particle41-terraform-state-ap-south-1"
  #   key            = "eks-cluster/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "particle41-terraform-lock"
  #   encrypt        = true
  # }
}
