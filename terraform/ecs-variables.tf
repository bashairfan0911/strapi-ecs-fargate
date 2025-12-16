variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "ap-south-1"
}

variable "db_password" {
  type        = string
  description = "RDS database password"
  sensitive   = true
  default     = "strapiECS2024!"
}

variable "desired_count" {
  type        = number
  description = "Desired number of ECS tasks"
  default     = 2
}

variable "min_capacity" {
  type        = number
  description = "Minimum number of ECS tasks for autoscaling"
  default     = 1
}

variable "max_capacity" {
  type        = number
  description = "Maximum number of ECS tasks for autoscaling"
  default     = 4
}
