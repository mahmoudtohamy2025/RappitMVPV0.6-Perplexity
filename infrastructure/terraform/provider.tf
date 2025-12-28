provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "RAPPIT"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
