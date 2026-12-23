terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
  # Configure a remote backend (S3 + DynamoDB lock) for real use.
  # backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "terraform-aws-ecs-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

module "vpc" {
  source             = "../../modules/vpc"
  name               = "${var.name}-${var.environment}"
  cidr_block         = var.vpc_cidr
  az_count           = 2
  single_nat_gateway = var.single_nat_gateway
}

module "ecr" {
  source = "../../modules/ecr"
  name   = var.name
}

module "alb" {
  source            = "../../modules/alb"
  name              = "${var.name}-${var.environment}"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  container_port    = var.container_port
  health_check_path = var.health_check_path
  certificate_arn   = var.certificate_arn
}

module "cluster" {
  source              = "../../modules/ecs-cluster"
  name                = "${var.name}-${var.environment}"
  enable_ec2_capacity = var.enable_ec2_capacity
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
}

module "service" {
  source                = "../../modules/ecs-service"
  name                  = "${var.name}-${var.environment}"
  cluster_id            = module.cluster.cluster_id
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn
  image                 = var.image != "" ? var.image : "${module.ecr.repository_url}:${var.image_tag}"
  container_port        = var.container_port
  cpu                   = var.cpu
  memory                = var.memory
  desired_count         = var.desired_count
  aws_region            = var.aws_region

  environment = {
    APP_ENV = var.environment
  }
}
