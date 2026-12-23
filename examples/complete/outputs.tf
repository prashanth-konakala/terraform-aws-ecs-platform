output "alb_dns_name" {
  description = "Open this in a browser once tasks are healthy."
  value       = module.alb.alb_dns_name
}

output "ecr_repository_url" {
  description = "Push your image here."
  value       = module.ecr.repository_url
}

output "cluster_name" {
  description = "ECS cluster name."
  value       = module.cluster.cluster_name
}

output "service_name" {
  description = "ECS service name."
  value       = module.service.service_name
}
