output "cluster_id" {
  description = "ID (ARN) of the ECS cluster."
  value       = aws_ecs_cluster.this.id
}

output "cluster_arn" {
  description = "ARN of the ECS cluster."
  value       = aws_ecs_cluster.this.arn
}

output "cluster_name" {
  description = "Name of the ECS cluster."
  value       = aws_ecs_cluster.this.name
}

output "ec2_capacity_provider_name" {
  description = "Name of the EC2 capacity provider, or empty when EC2 capacity is disabled."
  value       = var.enable_ec2_capacity ? aws_ecs_capacity_provider.ec2[0].name : ""
}
