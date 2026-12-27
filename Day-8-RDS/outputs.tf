output "rds_endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.day_8.endpoint
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = aws_db_instance.day_8.id
}

output "db_password" {
  description = "Generated database password"
  value       = random_password.db_password.result
  sensitive   = true
}
