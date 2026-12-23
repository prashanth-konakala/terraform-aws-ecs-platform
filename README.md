# Terraform AWS ECS Platform

A small, readable Terraform platform for running containers on Amazon ECS.
It builds the network, the load balancer, the image registry, the ECS cluster,
and a service that can scale up and down on its own.

Think of it like setting up a restaurant:

- **VPC** is the building and its rooms (public rooms face the street,
  private rooms stay inside).
- **ALB (Application Load Balancer)** is the front desk that sends each
  visitor to a healthy table.
- **ECR** is the pantry where container images are stored.
- **ECS** is the kitchen staff scheduler: it starts, stops, and replaces
  containers so the right number are always running.
- **Fargate** means AWS runs the kitchen hardware for you. **EC2 capacity**
  means you bring your own servers when you need that control.

## What is included

| Module | What it creates |
| --- | --- |
| `modules/vpc` | VPC, public/private subnets across AZs, internet gateway, NAT gateway(s), route tables |
| `modules/alb` | Application Load Balancer, security group, target group, HTTP listener, optional HTTPS listener |
| `modules/ecr` | ECR repository with scan-on-push and a lifecycle policy |
| `modules/ecs-cluster` | ECS cluster with Fargate / Fargate Spot capacity providers and optional EC2 capacity (ASG + launch template) |
| `modules/ecs-service` | Task definition, ECS service, CloudWatch log group, IAM roles, CPU/memory autoscaling |

## Quick start

> This creates real AWS resources and can incur cost. Review the plan first,
> use a sandbox account while learning, and destroy resources you no longer need.

```bash
cd examples/complete
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set your region, image, and domain/certificate if any.
terraform init
terraform plan
terraform apply
```

When you are done experimenting:

```bash
terraform destroy
```

For a smaller starting point, see `examples/minimal-fargate`.

## Design choices, in plain English

- **Private by default.** Tasks run in private subnets. Only the load
  balancer faces the internet.
- **Health checks decide traffic.** The ALB only sends requests to tasks
  that pass the health check path you configure.
- **Safe rollouts.** The ECS deployment circuit breaker rolls back a
  deployment automatically if new tasks keep failing.
- **Autoscaling with guard rails.** CPU and memory target-tracking policies
  scale between a minimum and maximum you set, so cost stays bounded.
- **Immutable image tags by default.** A tag such as `v1.2.3` cannot be
  overwritten, which makes rollbacks predictable.
- **Logs in one place.** Container logs go to a CloudWatch log group with a
  retention period you control.

## Repository layout

```text
.
├── modules/
│   ├── vpc/
│   ├── alb/
│   ├── ecr/
│   ├── ecs-cluster/
│   └── ecs-service/
├── examples/
│   ├── complete/
│   └── minimal-fargate/
├── docs/
│   └── architecture.md
└── .github/workflows/terraform-ci.yml
```

## Requirements

- Terraform `>= 1.6`
- AWS provider `>= 5.0`
- An AWS account and credentials configured outside this repo
  (for example via `aws configure` or environment variables).
  Never commit credentials or real `terraform.tfvars` files.

## CI

GitHub Actions runs `terraform fmt -check`, `terraform validate`
(without a backend), and TFLint on every push and pull request.
CI never applies changes and needs no AWS credentials.

## Further reading

- [Architecture](docs/architecture.md)
- [Complete example](examples/complete/README.md)

## License

MIT — see [LICENSE](LICENSE).
