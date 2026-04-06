output "namespace" {
  description = "Namespace where ArgoCD is installed"
  value       = helm_release.argocd.namespace
}

output "argocd_access" {
  description = "Command to port-forward the ArgoCD UI"
  value       = "kubectl port-forward svc/argo-cd-argocd-server 8443:443 -n argocd"
}
