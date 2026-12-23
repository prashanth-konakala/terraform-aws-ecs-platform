variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "image" {
  description = "Container image to run."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:stable"
}
