output "state_bucket_name" {
  description = "The name of the S3 bucket used for Terraform state"
  value       = aws_s3_bucket.tf_state.bucket
}
output "aws_region" {
  description = "The AWS region where resources are deployed"
  value       = var.aws_region
}


output "github_plan_role_arn" {
  description = "Role for pull request plans (Github secret AWS_PLAN_ROLE_ARN)"
  value       = aws_iam_role.github_plan.arn
}

output "github_apply_role_arn" {
  description = "Role for applies (Github secret AWS_APPLY_ROLE_ARN)"
  value       = aws_iam_role.github_apply.arn

}