resource "random_id" "id" {
  byte_length = 4
}

resource "aws_s3_bucket" "sensor_data" {
  bucket        = "${var.environment}-${var.project_name}-sensor-data-${random_id.id.hex}"
  force_destroy = true

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_s3_bucket" "athena_results" {
  bucket        = "${var.environment}-${var.project_name}-athena-results-${random_id.id.hex}"
  force_destroy = true

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

// nuevo 

resource "aws_instance" "mongodb" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.mongodb_sg_id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  user_data = templatefile("${path.module}/scripts/install_mongodb.sh", {
    mongo_username     = var.mongo_username
    mongo_password     = var.mongo_password
    mongo_app_username = var.mongo_app_username
    mongo_app_password = var.mongo_app_password
    mongo_database     = var.mongo_database
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-mongodb"
    Environment = var.environment
  }
}
