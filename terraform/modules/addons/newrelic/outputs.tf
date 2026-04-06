output "namespace" {
  description = "Namespace where New Relic is installed"
  value       = helm_release.newrelic.namespace
}

output "helm_release_name" {
  description = "Helm release name"
  value       = helm_release.newrelic.name
}
