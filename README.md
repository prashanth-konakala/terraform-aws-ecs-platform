# terraform-aws-ecs-platform

Terraform + AWS ECS platform — a **learning and portfolio project in progress** for building reliable, observable and cost-aware container platforms.

> Status: design and documentation phase. This repository does not claim to be production infrastructure. Code modules will be added incrementally, with examples clearly marked as placeholders until they are tested.

## Goals

- Provision an Amazon ECS platform entirely with Terraform
- Support both ECS on **Fargate** (serverless) and **EC2** capacity providers
- Make blue-green releases, autoscaling and observability first-class concerns
- Apply FinOps practices from day one: tagging, cost allocation and right-sizing
- Document SRE practices: SLOs/SLIs, health checks, alarms and runbooks

## Planned architecture

```text
Users -> Route 53 -> Application Load Balancer -> ECS Service (Fargate / EC2)
                                                      |
                                               Task definitions
                                                      |
                            ECR (images)     CloudWatch / Splunk / Dynatrace (observability)

Networking: VPC with public/private subnets across multiple Availability Zones,
NAT gateways, security groups and VPC endpoints where appropriate.
```

## Planned modules

| Module | Purpose |
| --- | --- |
| `modules/vpc` | VPC, subnets, route tables, NAT, endpoints |
| `modules/alb` | Application Load Balancer, listeners, target groups |
| `modules/ecr` | Container registries, lifecycle policies, image scanning |
| `modules/ecs-cluster` | ECS cluster, capacity providers (Fargate and EC2) |
| `modules/ecs-service` | Task definitions, services, deployment configuration |
| `modules/autoscaling` | Service autoscaling on CPU, memory and request count |
| `modules/blue-green` | Blue-green deployment support and traffic shifting |
| `modules/observability` | Log groups, metrics, alarms, Splunk/Dynatrace integration notes |
| `modules/finops` | Standard tags, budgets and cost-allocation conventions |

## Key design themes

### Reliability (SRE)

- Multi-AZ networking and service placement
- Health checks and graceful task draining
- SLO/SLI definitions with alerting on error budgets
- Rollback-friendly, blue-green release strategy

### Observability and AIOps

- Structured application logs shipped to Splunk
- Dynatrace for APM, distributed tracing and anomaly detection
- CloudWatch metrics and alarms as the AWS-native baseline

### FinOps

- Mandatory tags: `Project`, `Environment`, `Owner`, `CostCentre`
- Fargate vs EC2 cost comparison for different workload shapes
- Right-sizing tasks from observed CPU/memory utilisation
- Budgets and cost anomaly alerts

## Roadmap

- [x] Repository and project documentation
- [ ] VPC module with multi-AZ public/private subnets
- [ ] ECR module with lifecycle policies
- [ ] ECS cluster module (Fargate first, EC2 capacity provider next)
- [ ] ECS service module with task definitions and autoscaling
- [ ] ALB with blue-green target groups and traffic shifting
- [ ] Observability: log shipping, dashboards and alarms
- [ ] FinOps: tagging policy, budgets and cost reports
- [ ] Example environment (`examples/dev`) with placeholder values
- [ ] CI checks: `terraform fmt`, `terraform validate`, tflint

## How to use (placeholders)

The commands below show the intended workflow once modules land. Values are placeholders — do not point them at a real AWS account without reviewing the code first.

```bash
# Placeholder workflow — modules are in progress
terraform init
terraform plan -var-file=environments/dev.tfvars
terraform apply -var-file=environments/dev.tfvars
```

Example variables (placeholders only):

```hcl
# environments/dev.tfvars (example)
aws_region   = "ap-south-1"
project_name = "ecs-platform"
environment  = "dev"
```

## Author

Prashanth Konakala — DevOps & Site Reliability Engineer

- GitHub: https://github.com/prashanth-konakala
- LinkedIn: https://www.linkedin.com/in/prashanth-konakala-15929962
