variable "region" {
  description = "AWS region to deploy the infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "particle41-eks-cluster"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.31"
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
  default     = "particle41-vpc"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "m6a.large"
}

variable "node_desired_count" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "app_image" {
  description = "Docker image for the SimpleTimeService application"
  type        = string
  default     = "public.ecr.aws/x9d8x9g6/particle41/simpletimeservice:1.0.0"
}

# ── Addon toggles ────────────────────────────────────────────────────
variable "enable_argocd" {
  description = "Install ArgoCD addon"
  type        = bool
  default     = true
}

variable "enable_aws_lbc" {
  description = "Install AWS Load Balancer Controller addon"
  type        = bool
  default     = true
}

variable "enable_efs_csi" {
  description = "Install EFS CSI Driver addon"
  type        = bool
  default     = true
}

variable "enable_prometheus" {
  description = "Install Prometheus + Grafana monitoring stack"
  type        = bool
  default     = true
}

variable "enable_newrelic" {
  description = "Install New Relic observability addon"
  type        = bool
  default     = false
}

variable "newrelic_license_key" {
  description = "New Relic license key (required when enable_newrelic = true)"
  type        = string
  sensitive   = true
  default     = ""
}
