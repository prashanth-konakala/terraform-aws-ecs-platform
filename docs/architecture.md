# Architecture

## Request flow

```text
Internet
   |
   v
Application Load Balancer  (public subnets, health-checked target group)
   |
   v
ECS service tasks          (private subnets, Fargate or EC2 capacity)
   |
   +--> CloudWatch Logs
   +--> ECR (image pull at task start, via NAT or VPC endpoints)
   +--> Application dependencies (databases, queues, APIs)
```

## Components

### Network (`modules/vpc`)
- One VPC with DNS support enabled.
- Public subnets host the ALB and NAT gateway(s).
- Private subnets host ECS tasks.
- `single_nat_gateway = true` keeps learning/dev costs down;
  set it to `false` for one NAT gateway per AZ in production.

### Load balancer (`modules/alb`)
- Internet-facing ALB with a security group allowing HTTP (and HTTPS
  when a certificate ARN is supplied).
- Target group uses `ip` targets, which is required for Fargate
  `awsvpc` networking and also works for EC2 tasks in `awsvpc` mode.
- HTTP redirects to HTTPS when a certificate is configured.

### Image registry (`modules/ecr`)
- Scan-on-push enabled.
- Lifecycle policy expires untagged images and caps retained tagged images.

### Cluster (`modules/ecs-cluster`)
- Container Insights enabled.
- Fargate and Fargate Spot capacity providers registered by default.
- Optional EC2 capacity: an Auto Scaling group of ECS-optimized instances
  registered as a capacity provider with managed scaling.

### Service (`modules/ecs-service`)
- Task definition with CPU/memory, port mappings, environment variables,
  secrets references, and `awslogs` logging.
- Separate task execution role (pull image, write logs) and task role
  (what the application itself may call).
- Deployment circuit breaker with automatic rollback.
- Application Auto Scaling target with CPU and memory target tracking.

## Scaling behaviour

- **Task count** scales on average CPU/memory utilisation.
- **EC2 capacity** (when enabled) scales the ASG so pending tasks get hosts.
- Set `min_capacity >= 2` across at least two AZs for availability.

## Security notes

- Tasks accept traffic only from the ALB security group.
- No inbound ports are opened directly to tasks from the internet.
- Secrets are passed as references (Secrets Manager / SSM ARNs),
  never as plain values in Terraform code.
- Enable VPC endpoints for ECR/Logs/S3 if you want to avoid NAT traffic.

## Cost notes

Main cost drivers: ALB hours, NAT gateway hours/data, Fargate vCPU/memory,
EC2 instances (if enabled), and log ingestion/retention. The minimal
example and `single_nat_gateway = true` keep a learning setup inexpensive.
