output "db_address" {
  description = "Hostname of the database"
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Database port"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.this.db_name
}

#ARN only says where the secret is ; it isnt a password itself
output "db_secret_arn" {
  description = "ARN of the Secrets Managersercret holding the master credentials"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}