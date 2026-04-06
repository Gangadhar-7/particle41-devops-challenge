locals {
  tags = {
    Project     = "particle41-challenge"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# ── Networking ────────────────────────────────────────────────────────
module "networking" {
  source = "./modules/networking"

  vpc_name             = var.vpc_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  cluster_name         = var.cluster_name
  tags                 = local.tags
}

# ── EKS Cluster ──────────────────────────────────────────────────────
module "eks_cluster" {
  source = "./modules/eks-cluster"

  cluster_name       = var.cluster_name
  cluster_version    = var.cluster_version
  vpc_id             = module.networking.vpc_id
  subnet_ids         = module.networking.private_subnet_ids
  node_instance_type = var.node_instance_type
  node_desired_size  = var.node_desired_count
  tags               = local.tags
}

# ── Application Deployment ───────────────────────────────────────────
module "kubernetes_app" {
  source     = "./modules/kubernetes-app"
  depends_on = [module.eks_cluster]

  app_name                 = "simpletimeservice"
  app_image                = var.app_image
  replicas                 = 2
  enable_fluentbit_sidecar = true
}

# ══════════════════════════════════════════════════════════════════════
#  ADDONS
# ══════════════════════════════════════════════════════════════════════

# ── ArgoCD ────────────────────────────────────────────────────────────
module "argocd" {
  source = "./modules/addons/argocd"
  count  = var.enable_argocd ? 1 : 0

  depends_on   = [module.eks_cluster]
  cluster_name = var.cluster_name
}

# ── AWS Load Balancer Controller ─────────────────────────────────────
module "aws_lbc" {
  source = "./modules/addons/aws-load-balancer-controller"
  count  = var.enable_aws_lbc ? 1 : 0

  depends_on        = [module.eks_cluster]
  cluster_name      = var.cluster_name
  region            = var.region
  vpc_id            = module.networking.vpc_id
  oidc_provider_arn = module.eks_cluster.oidc_provider_arn
}

# ── EFS CSI Driver ───────────────────────────────────────────────────
module "efs_csi" {
  source = "./modules/addons/efs-csi-driver"
  count  = var.enable_efs_csi ? 1 : 0

  depends_on        = [module.eks_cluster]
  cluster_name      = var.cluster_name
  region            = var.region
  oidc_provider_arn = module.eks_cluster.oidc_provider_arn
}

# ── Prometheus + Grafana ─────────────────────────────────────────────
module "prometheus" {
  source = "./modules/addons/prometheus"
  count  = var.enable_prometheus ? 1 : 0

  depends_on = [module.eks_cluster]
}

# ── New Relic ────────────────────────────────────────────────────────
module "newrelic" {
  source = "./modules/addons/newrelic"
  count  = var.enable_newrelic ? 1 : 0

  depends_on           = [module.eks_cluster]
  cluster_name         = var.cluster_name
  newrelic_license_key = var.newrelic_license_key
}
