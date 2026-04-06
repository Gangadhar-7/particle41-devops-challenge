resource "helm_release" "prometheus" {
  name             = "prometheus"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.prometheus_chart_version
  namespace        = "monitoring"
  create_namespace = true

  values = [yamlencode({
    prometheus = {
      prometheusSpec = {
        retention = var.prometheus_retention
        resources = {
          requests = {
            cpu    = "200m"
            memory = "512Mi"
          }
        }
      }
    }
    grafana = {
      enabled       = true
      adminPassword = var.grafana_admin_password
    }
    alertmanager = {
      enabled = var.enable_alertmanager
    }
  })]
}
