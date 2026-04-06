output "namespace" {
  description = "Namespace where Prometheus is installed"
  value       = helm_release.prometheus.namespace
}

output "grafana_access" {
  description = "Command to port-forward Grafana dashboard"
  value       = "kubectl port-forward svc/${helm_release.prometheus.name}-grafana 3000:80 -n ${helm_release.prometheus.namespace}"
}
