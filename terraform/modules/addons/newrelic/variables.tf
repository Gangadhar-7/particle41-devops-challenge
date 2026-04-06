variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "newrelic_chart_version" {
  description = "Version of the New Relic nri-bundle Helm chart"
  type        = string
  default     = "5.0.87"
}

variable "newrelic_license_key" {
  description = "New Relic license key"
  type        = string
  sensitive   = true
}
