variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Application name."
  type        = string
  default     = "my-app"
}

variable "environment" {
  description = "Environment name, for example dev or prod."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway to reduce cost."
  type        = bool
  default     = true
}

variable "enable_ec2_capacity" {
  description = "Also create EC2 capacity in the cluster."
  type        = bool
  default     = false
}

variable "image" {
  description = "Full image reference. Leave empty to use the ECR repo created here with image_tag."
  type        = string
  default     = ""
}

variable "image_tag" {
  description = "Image tag in the ECR repository."
  type        = string
  default     = "v1.0.0"
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "Health check path."
  type        = string
  default     = "/health"
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN for HTTPS."
  type        = string
  default     = ""
}

variable "cpu" {
  description = "Task CPU units."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Task memory in MiB."
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Initial task count."
  type        = number
  default     = 2
}
