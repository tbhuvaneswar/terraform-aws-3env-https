output "alb_url" {
  value = "http://${module.alb.alb_dns_name}"
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "state_bucket_name" {
  value       = try(module.state_backend[0].bucket_name, null)
  description = "Only set if enable_state_backend=true and module applied"
}

output "state_lock_table_name" {
  value       = try(module.state_backend[0].dynamodb_table_name, null)
  description = "Only set if enable_state_backend=true and module applied"
}

output "https_url" {
  value       = var.enable_https ? "https://${var.domain_name}" : null
  description = "HTTPS URL when enable_https=true and Route53 record exists"
}

output "dns_fqdn" {
  value       = try(module.dns[0].fqdn, null)
  description = "Route53 record created (if enabled)"
}
