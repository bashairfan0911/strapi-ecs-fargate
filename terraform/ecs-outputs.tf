output "alb_dns_name" {
  value       = aws_lb.strapi_alb.dns_name
  description = "DNS name of the load balancer"
}

output "alb_url" {
  value       = "http://${aws_lb.strapi_alb.dns_name}"
  description = "URL to access Strapi application"
}

output "ecs_cluster_name" {
  value       = aws_ecs_cluster.strapi_cluster.name
  description = "Name of the ECS cluster"
}

output "ecs_service_name" {
  value       = aws_ecs_service.strapi_service.name
  description = "Name of the ECS service"
}

output "ecr_repository_url" {
  value       = aws_ecr_repository.strapi_repo.repository_url
  description = "ECR repository URL"
}

output "ecr_repository_name" {
  value       = aws_ecr_repository.strapi_repo.name
  description = "ECR repository name"
}

output "rds_endpoint" {
  value       = aws_db_instance.strapi_db.endpoint
  description = "RDS database endpoint"
}

output "rds_address" {
  value       = aws_db_instance.strapi_db.address
  description = "RDS database address"
}

output "s3_bucket_name" {
  value       = aws_s3_bucket.strapi_uploads.id
  description = "S3 bucket for Strapi uploads"
}

output "dynamodb_table_name" {
  value       = aws_dynamodb_table.strapi_sessions.name
  description = "DynamoDB table for sessions"
}

output "cloudwatch_log_group" {
  value       = aws_cloudwatch_log_group.strapi_ecs_logs.name
  description = "CloudWatch log group for ECS"
}

output "vpc_id" {
  value       = aws_vpc.strapi_vpc.id
  description = "VPC ID"
}
