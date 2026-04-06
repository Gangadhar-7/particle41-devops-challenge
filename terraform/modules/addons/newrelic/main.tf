resource "helm_release" "newrelic" {
  name             = "newrelic"
  repository       = "https://helm-charts.newrelic.com"
  chart            = "nri-bundle"
  version          = var.newrelic_chart_version
  namespace        = "newrelic"
  create_namespace = true

  values = [yamlencode({
    global = {
      licenseKey = var.newrelic_license_key
      cluster    = var.cluster_name
    }
    newrelic-infrastructure = {
      privileged = true
    }
    kube-state-metrics = {
      enabled = true
    }
    kubeEvents = {
      enabled = true
    }
    logging = {
      enabled = true
    }
  })]
}
