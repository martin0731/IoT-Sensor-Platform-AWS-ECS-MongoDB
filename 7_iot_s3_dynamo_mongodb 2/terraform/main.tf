terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Módulo de Red
module "networking" {
  source       = "./modules/networking"
  project_name = var.project_name
  environment  = var.environment
  region       = "us-east-1"
}

# Módulo de Almacenamiento (S3 + DynamoDB + MongoDB)
module "storage" {
  source       = "./modules/storage"
  project_name = var.project_name
  environment  = var.environment

  public_subnet_id   = module.networking.public_subnet_id
  mongodb_sg_id      = module.networking.mongodb_sg_id
  mongo_password     = var.mongo_password
  mongo_app_password = var.mongo_app_password
}

# Módulo de Base de Datos (DynamoDB)
module "database" {
  source       = "./modules/database"
  project_name = var.project_name
  environment  = var.environment
}

# Módulo de lambdas
module "lambdas" {
  source       = "./modules/lambdas"
  project_name = var.project_name
  environment  = var.environment

  lab_role_arn              = data.aws_iam_role.lab_role.arn
  mongodb_connection_string = module.storage.mongodb_connection_string
  mongo_database            = "iot_db"
  sensor_bucket_name        = module.storage.sensor_bucket_name
  sensor_bucket_arn         = module.storage.sensor_bucket_arn
  public_subnet_id          = module.networking.public_subnet_id
  lambda_sg_id              = module.networking.lambda_sg_id

  depends_on = [module.networking, module.storage]
}

# Módulo de IoT Core
module "iot" {
  source       = "./modules/iot"
  project_name = var.project_name
  environment  = var.environment

  lab_role_arn       = data.aws_iam_role.lab_role.arn
  account_id         = data.aws_caller_identity.current.account_id
  region             = data.aws_region.current.name
  iot_endpoint       = data.aws_iot_endpoint.iot_endpoint.endpoint_address
  root_ca_pem        = data.http.root_ca.response_body
  sensor_bucket_name = module.storage.sensor_bucket_name
  sensor_table_name  = module.database.sensor_table_name
  alert_lambda_arn   = module.lambdas.alert_lambda_arn

  depends_on = [module.lambdas]
}

# Módulo de ECS
module "compute" {
  source       = "./modules/compute"
  project_name = var.project_name
  environment  = var.environment

  lab_role_arn              = data.aws_iam_role.lab_role.arn
  api_image_uri             = "585817689596.dkr.ecr.us-east-1.amazonaws.com/api-fastapi-repo:latest"
  dynamodb_table_name       = module.database.sensor_table_name
  mongodb_connection_string = module.storage.mongodb_connection_string
  mongo_database            = "iot_db"
  vpc_id                    = module.networking.vpc_id
  public_subnet_id          = module.networking.public_subnet_id
}
