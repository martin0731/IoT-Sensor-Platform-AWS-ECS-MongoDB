variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "lab_role_arn" {
  type = string
}

variable "mongodb_connection_string" {
  type      = string
  sensitive = true
}

variable "mongo_database" {
  type    = string
  default = "iot_db"
}

variable "sensor_bucket_name" {
  type = string
}

variable "sensor_bucket_arn" {
  type = string
}

variable "public_subnet_id" {
  type = string
}

variable "lambda_sg_id" {
  type = string
}