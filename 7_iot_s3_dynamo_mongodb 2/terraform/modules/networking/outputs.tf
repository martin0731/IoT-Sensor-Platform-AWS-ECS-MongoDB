output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "mongodb_sg_id" {
  value = aws_security_group.mongodb.id
}

output "lambda_sg_id" {
  value = aws_security_group.lambda.id
}

output "vpc_endpoint_s3_id" {
  value = aws_vpc_endpoint.s3.id
}