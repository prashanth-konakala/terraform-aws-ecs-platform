output "cluster_name" {
  description = "ECS cluster name."
  value       = module.cluster.cluster_name
}

output "service_name" {
  description = "ECS service name."
  value       = module.service.service_name
}
