output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "ID of the launch template"
  value       = aws_launch_template.app.id
}

output "app_role_name" {
  description = "IAM role used by the app instance"
  value       = aws_iam_role.app.name
}
