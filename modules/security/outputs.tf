output "alb_sg_id" {
  description = "security group ID for the application load balancer "
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "Secruity Group ID for the app servers"
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "Security group ID for the database"
  value       = aws_security_group.db.id
}