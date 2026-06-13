output "sensor_bucket_name" {
  value       = aws_s3_bucket.sensor_data.bucket
  description = "Nombre del bucket de S3 para sensores"
}

output "athena_results_bucket_name" {
  value       = aws_s3_bucket.athena_results.bucket
  description = "Nombre del bucket de S3 para Athena"
}

// nuevo 

output "mongodb_private_ip" {
  value = aws_instance.mongodb.private_ip
}

output "mongodb_public_ip" {
  value = aws_instance.mongodb.public_ip
}

output "mongodb_connection_string" {
  value     = "mongodb://${var.mongo_app_username}:${var.mongo_app_password}@${aws_instance.mongodb.private_ip}:27017/${var.mongo_database}?authSource=${var.mongo_database}"
  sensitive = true
}

output "sensor_bucket_arn" {
  value       = aws_s3_bucket.sensor_data.arn
  description = "ARN del bucket de S3 para sensores"
}