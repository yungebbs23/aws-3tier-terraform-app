output "state_bucket_name" {
    description = "The name of the S3 bucket used for Terraform state"
     value = aws_s3_bucket.tf_state.bucket
 }
 output "aws_region" {
    description = "The AWS region where resources are deployed"
    value       = var.aws_region
 }
