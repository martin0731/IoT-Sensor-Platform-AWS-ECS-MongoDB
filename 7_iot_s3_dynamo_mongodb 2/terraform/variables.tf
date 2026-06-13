variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "iot-edge"
}

variable "environment" {
  description = "Entorno de despliegue"
  type        = string
  default     = "lab"
}

variable "mongo_password" {
  description = "Contraseña root de MongoDB"
  type        = string
  sensitive   = true
}

variable "mongo_app_password" {
  description = "Contraseña usuario de aplicación MongoDB"
  type        = string
  sensitive   = true
}