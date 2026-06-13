output "iot_endpoint" {
  description = "El endpoint de AWS IoT Core"
  value       = data.aws_iot_endpoint.iot_endpoint.endpoint_address
}

output "mongodb_public_ip" {
  value = module.storage.mongodb_public_ip
}

output "mongodb_private_ip" {
  value = module.storage.mongodb_private_ip
}

output "mongodb_connection_string" {
  value     = module.storage.mongodb_connection_string
  sensitive = true
}