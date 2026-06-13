output "s3_to_mongodb_arn" {
  value = aws_lambda_function.s3_to_mongodb.arn
}

output "s3_to_mongodb_name" {
  value = aws_lambda_function.s3_to_mongodb.function_name
}

output "alert_lambda_arn" {
  value = aws_lambda_function.alert_lambda.arn
}

output "sqs_queue_url" {
  value = aws_sqs_queue.alerts.url
}