output "tag_policy_id" {
  description = "ID da Tag Policy."
  value       = module.tag_policy.id
}

output "restrict_regions_id" {
  description = "ID da SCP de regiões."
  value       = module.restrict_regions.id
}
