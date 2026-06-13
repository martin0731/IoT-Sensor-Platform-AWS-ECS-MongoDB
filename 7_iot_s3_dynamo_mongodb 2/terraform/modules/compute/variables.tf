variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "lab_role_arn" {
  type = string
}

variable "api_image_uri" {
  type        = string
  description = "URI de la imagen en ECR"
}

variable "dynamodb_table_name" {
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

variable "vpc_id" {
  type = string
}

variable "public_subnet_id" {
  type = string
}