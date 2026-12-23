# Complete example

Creates the full stack: VPC, ECR, ALB, ECS cluster, and an autoscaling
ECS service behind the load balancer.

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

Push an image to the ECR repository URL from the outputs, using the
`image_tag` you configured, then wait for the service to become healthy
and open the ALB DNS name.

> Creates billable AWS resources. Run `terraform destroy` when finished.
