region             = "ap-south-1"
cluster_name       = "particle41-eks-cluster"
cluster_version    = "1.31"
vpc_name           = "particle41-vpc"
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
node_instance_type = "m6a.large"
node_desired_count = 2
app_image          = "public.ecr.aws/x9d8x9g6/particle41/simpletimeservice:1.0.0"

# Addons
enable_argocd     = true
enable_aws_lbc    = true
enable_efs_csi    = true
enable_prometheus  = true
enable_newrelic    = false
# newrelic_license_key = "" # Set via TF_VAR_newrelic_license_key or -var flag
