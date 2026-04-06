variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "argocd_chart_version" {
  description = "ArgoCD Helm chart version"
  type        = string
  default     = "7.8.0"
}
