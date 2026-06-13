variable "project_name" { type = string }
variable "environment" { type = string }
variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "public_subnet_id" {
  type = string
}

variable "mongodb_sg_id" {
  type = string
}

variable "mongo_username" {
  type      = string
  default   = "admin"
  sensitive = true
}

variable "mongo_password" {
  type      = string
  sensitive = true
}

variable "mongo_app_username" {
  type      = string
  default   = "iot_app"
  sensitive = true
}

variable "mongo_app_password" {
  type      = string
  sensitive = true
}

variable "mongo_database" {
  type    = string
  default = "iot_db"
}

variable "key_name" {
  description = "Nombre del key pair para SSH"
  type        = string
  default     = "vockey"
}