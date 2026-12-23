variable "name" {
  description = "Service and task family name."
  type        = string
}

variable "cluster_id" {
  description = "ECS cluster ID/ARN to run the service in."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the task security group."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for tasks."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ALB security group allowed to reach the container port. Empty disables the rule."
  type        = string
  default     = ""
}

variable "target_group_arn" {
  description = "ALB target group ARN. Empty runs the service without a load balancer."
  type        = string
  default     = ""
}

variable "image" {
  description = "Full container image reference, for example 123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app:v1.0.0"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Task CPU units (256 = 0.25 vCPU for Fargate)."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Task memory in MiB."
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Initial number of tasks."
  type        = number
  default     = 2
}

variable "launch_type" {
  description = "FARGATE or EC2. Ignored when capacity_provider_strategy is set."
  type        = string
  default     = "FARGATE"

  validation {
    condition     = contains(["FARGATE", "EC2"], var.launch_type)
    error_message = "launch_type must be FARGATE or EC2."
  }
}

variable "capacity_provider_strategy" {
  description = "Optional capacity provider strategy, for example [{ capacity_provider = \"FARGATE_SPOT\", weight = 1 }]."
  type = list(object({
    capacity_provider = string
    weight            = number
    base              = optional(number, 0)
  }))
  default = []
}

variable "environment" {
  description = "Plain environment variables for the container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets as name => Secrets Manager/SSM ARN. Values never live in code."
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  description = "Region used for the awslogs driver."
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 30
}

variable "enable_autoscaling" {
  description = "Enable CPU/memory target-tracking autoscaling."
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum task count when autoscaling."
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum task count when autoscaling."
  type        = number
  default     = 10
}

variable "cpu_target_percent" {
  description = "Target average CPU utilisation for autoscaling."
  type        = number
  default     = 65
}

variable "memory_target_percent" {
  description = "Target average memory utilisation for autoscaling."
  type        = number
  default     = 75
}

variable "task_role_policy_arns" {
  description = "Extra IAM policy ARNs to attach to the task role (what the app itself may call)."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
