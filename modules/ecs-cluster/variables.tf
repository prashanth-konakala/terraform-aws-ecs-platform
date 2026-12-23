variable "name" {
  description = "ECS cluster name."
  type        = string
}

variable "enable_ec2_capacity" {
  description = "Also create EC2 capacity (ASG + capacity provider) in addition to Fargate."
  type        = bool
  default     = false
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EC2 container instances (required when EC2 capacity is enabled)."
  type        = list(string)
  default     = []
}

variable "vpc_id" {
  description = "VPC ID for the EC2 instance security group (required when EC2 capacity is enabled)."
  type        = string
  default     = ""
}

variable "ec2_instance_type" {
  description = "Instance type for EC2 container instances."
  type        = string
  default     = "t3.medium"
}

variable "ec2_min_size" {
  description = "Minimum number of EC2 container instances."
  type        = number
  default     = 1
}

variable "ec2_max_size" {
  description = "Maximum number of EC2 container instances."
  type        = number
  default     = 3
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
