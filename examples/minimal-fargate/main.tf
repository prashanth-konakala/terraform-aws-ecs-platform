terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source             = "../../modules/vpc"
  name               = "minimal"
  az_count           = 2
  single_nat_gateway = true
}

module "cluster" {
  source = "../../modules/ecs-cluster"
  name   = "minimal"
}

# A single Fargate service with no load balancer: useful for workers
# and for learning the moving parts with the least cost.
module "service" {
  source             = "../../modules/ecs-service"
  name               = "minimal-worker"
  cluster_id         = module.cluster.cluster_id
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  image              = var.image
  cpu                = 256
  memory             = 512
  desired_count      = 1
  aws_region         = var.aws_region
  enable_autoscaling = false
}
