provider "aws" {
  region = var.aws_region

  # Applied to every resource this configuration creates.
  default_tags {

    tags = local.common_tags

  }
}
