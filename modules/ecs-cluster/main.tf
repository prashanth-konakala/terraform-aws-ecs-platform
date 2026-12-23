resource "aws_ecs_cluster" "this" {
  name = var.name
  tags = merge(var.tags, { Name = var.name })

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

# --- Optional EC2 capacity -------------------------------------------------

data "aws_ssm_parameter" "ecs_ami" {
  count = var.enable_ec2_capacity ? 1 : 0
  name  = "/aws/service/ecs/optimized-ami/amazon-linux-2023/recommended/image_id"
}

resource "aws_iam_role" "ec2_instance" {
  count = var.enable_ec2_capacity ? 1 : 0
  name  = "${var.name}-ecs-instance"
  tags  = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_instance" {
  count      = var.enable_ec2_capacity ? 1 : 0
  role       = aws_iam_role.ec2_instance[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

resource "aws_iam_instance_profile" "ec2_instance" {
  count = var.enable_ec2_capacity ? 1 : 0
  name  = "${var.name}-ecs-instance"
  role  = aws_iam_role.ec2_instance[0].name
}

resource "aws_security_group" "ec2_instance" {
  count       = var.enable_ec2_capacity ? 1 : 0
  name        = "${var.name}-ecs-instance"
  description = "ECS container instances: outbound only by default"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-ecs-instance" })

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_launch_template" "ec2" {
  count         = var.enable_ec2_capacity ? 1 : 0
  name_prefix   = "${var.name}-ecs-"
  image_id      = data.aws_ssm_parameter.ecs_ami[0].value
  instance_type = var.ec2_instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_instance[0].name
  }

  vpc_security_group_ids = [aws_security_group.ec2_instance[0].id]

  user_data = base64encode(<<-EOT
    #!/bin/bash
    echo "ECS_CLUSTER=${var.name}" >> /etc/ecs/ecs.config
  EOT
  )

  tag_specifications {
    resource_type = "instance"
    tags          = merge(var.tags, { Name = "${var.name}-ecs-instance" })
  }
}

resource "aws_autoscaling_group" "ec2" {
  count               = var.enable_ec2_capacity ? 1 : 0
  name_prefix         = "${var.name}-ecs-"
  vpc_zone_identifier = var.private_subnet_ids
  min_size            = var.ec2_min_size
  max_size            = var.ec2_max_size
  desired_capacity    = var.ec2_min_size

  launch_template {
    id      = aws_launch_template.ec2[0].id
    version = "$Latest"
  }

  tag {
    key                 = "AmazonECSManaged"
    value               = "true"
    propagate_at_launch = true
  }
}

resource "aws_ecs_capacity_provider" "ec2" {
  count = var.enable_ec2_capacity ? 1 : 0
  name  = "${var.name}-ec2"
  tags  = var.tags

  auto_scaling_group_provider {
    auto_scaling_group_arn         = aws_autoscaling_group.ec2[0].arn
    managed_termination_protection = "ENABLED"

    managed_scaling {
      status                    = "ENABLED"
      target_capacity           = 90
      minimum_scaling_step_size = 1
      maximum_scaling_step_size = 2
    }
  }
}

resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name = aws_ecs_cluster.this.name

  capacity_providers = concat(
    ["FARGATE", "FARGATE_SPOT"],
    var.enable_ec2_capacity ? [aws_ecs_capacity_provider.ec2[0].name] : []
  )

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
    base              = 1
  }
}
