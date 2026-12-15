output "cluster_name" {
  value = module.eks.cluster_name
}
output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
output "cluster_certificate_authority_data" {
  value     = module.eks.cluster_certificate_authority_data
  sensitive = true
}
output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}
output "node_security_group_id" {
  description = "Security group associated with EKS worker nodes"
  value       = module.eks.node_security_group_id
}