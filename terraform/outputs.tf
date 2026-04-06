# ── Networking ────────────────────────────────────────────────────────
output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnets" {
  description = "The IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnets" {
  description = "The IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

# ── EKS ──────────────────────────────────────────────────────────────
output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = module.eks_cluster.cluster_name
}

output "cluster_endpoint" {
  description = "The endpoint for the EKS cluster API server"
  value       = module.eks_cluster.cluster_endpoint
}

output "configure_kubectl" {
  description = "Command to configure kubectl for the cluster"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${var.cluster_name}"
}

# ── Application ──────────────────────────────────────────────────────
output "app_service" {
  description = "Name of the deployed Kubernetes service"
  value       = module.kubernetes_app.service_name
}

# ── Addon: ArgoCD ────────────────────────────────────────────────────
output "argocd_access" {
  description = "Port-forward command for ArgoCD UI"
  value       = var.enable_argocd ? module.argocd[0].argocd_access : null
}

# ── Addon: Prometheus + Grafana ──────────────────────────────────────
output "grafana_access" {
  description = "Port-forward command for Grafana dashboard"
  value       = var.enable_prometheus ? module.prometheus[0].grafana_access : null
}
