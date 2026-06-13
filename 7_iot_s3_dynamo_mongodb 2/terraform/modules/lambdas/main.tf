# Empaquetar el código como ZIP
data "archive_file" "s3_to_mongodb" {
  type        = "zip"
  source_dir  = "${path.module}/functions/s3_to_mongodb"
  output_path = "${path.module}/functions/s3_to_mongodb.zip"
}

# Lambda: S3 → MongoDB
resource "aws_lambda_function" "s3_to_mongodb" {
  function_name    = "${var.project_name}-${var.environment}-s3-to-mongodb"
  filename         = data.archive_file.s3_to_mongodb.output_path
  source_code_hash = data.archive_file.s3_to_mongodb.output_base64sha256
  role             = var.lab_role_arn
  handler          = "lambda_function.handler"
  runtime          = "python3.11"
  timeout          = 30

  environment {
    variables = {
      MONGODB_URI      = var.mongodb_connection_string
      MONGODB_DATABASE = var.mongo_database
    }
  }

  vpc_config {
    subnet_ids         = [var.public_subnet_id]
    security_group_ids = [var.lambda_sg_id]
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Permiso para que S3 pueda invocar la Lambda
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_to_mongodb.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = var.sensor_bucket_arn
}

# Trigger: S3 notifica a la Lambda cuando llega un objeto
resource "aws_s3_bucket_notification" "sensor_data_trigger" {
  bucket = var.sensor_bucket_name

  lambda_function {
    lambda_function_arn = aws_lambda_function.s3_to_mongodb.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_s3]
}

# ============================================================
# SQS Queue para alertas
# ============================================================
resource "aws_sqs_queue" "alerts" {
  name                      = "${var.project_name}-${var.environment}-alerts"
  message_retention_seconds = 86400

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# ============================================================
# Lambda de Alerta: IoT → SQS
# ============================================================
data "archive_file" "alert_lambda" {
  type        = "zip"
  source_dir  = "${path.module}/functions/alert_lambda"
  output_path = "${path.module}/functions/alert_lambda.zip"
}

resource "aws_lambda_function" "alert_lambda" {
  function_name    = "${var.project_name}-${var.environment}-alert"
  filename         = data.archive_file.alert_lambda.output_path
  source_code_hash = data.archive_file.alert_lambda.output_base64sha256
  role             = var.lab_role_arn
  handler          = "lambda_function.handler"
  runtime          = "python3.11"
  timeout          = 30

  environment {
    variables = {
      SQS_QUEUE_URL = aws_sqs_queue.alerts.url
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Permiso para que IoT Core pueda invocar la Lambda de alerta
resource "aws_lambda_permission" "allow_iot_alert" {
  statement_id  = "AllowIoTInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.alert_lambda.function_name
  principal     = "iot.amazonaws.com"
}

# ============================================================
# Lambda de CloudWatch: SQS → CloudWatch Logs
# ============================================================
data "archive_file" "cloudwatch_lambda" {
  type        = "zip"
  source_dir  = "${path.module}/functions/cloudwatch_lambda"
  output_path = "${path.module}/functions/cloudwatch_lambda.zip"
}

resource "aws_lambda_function" "cloudwatch_lambda" {
  function_name    = "${var.project_name}-${var.environment}-cloudwatch"
  filename         = data.archive_file.cloudwatch_lambda.output_path
  source_code_hash = data.archive_file.cloudwatch_lambda.output_base64sha256
  role             = var.lab_role_arn
  handler          = "lambda_function.handler"
  runtime          = "python3.11"
  timeout          = 30

  environment {
    variables = {
      LOG_GROUP_NAME  = "/iot/${var.project_name}-${var.environment}-alerts"
      LOG_STREAM_NAME = "urgency-alerts"
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Trigger: SQS dispara la Lambda de CloudWatch
resource "aws_lambda_event_source_mapping" "sqs_to_cloudwatch" {
  event_source_arn = aws_sqs_queue.alerts.arn
  function_name    = aws_lambda_function.cloudwatch_lambda.arn
  batch_size       = 1
  enabled          = true
}

# CloudWatch Log Group para las alertas
resource "aws_cloudwatch_log_group" "alerts" {
  name              = "/iot/${var.project_name}-${var.environment}-alerts"
  retention_in_days = 7
}

