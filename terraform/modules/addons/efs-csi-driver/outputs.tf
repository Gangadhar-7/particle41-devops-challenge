output "iam_role_arn" {
  description = "IAM Role ARN for the EFS CSI Driver"
  value       = aws_iam_role.efs_csi.arn
}

output "helm_release_name" {
  description = "Helm release name"
  value       = helm_release.efs_csi.name
}
