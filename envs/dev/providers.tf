provider "aws" {
  region = var.aws_region

  # Applied to every resource this configuration creates.
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Repository  = "aws-3tier-terraform-app"
    }
  }
}