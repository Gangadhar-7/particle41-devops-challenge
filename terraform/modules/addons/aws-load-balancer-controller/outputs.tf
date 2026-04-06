output "iam_role_arn" {
  description = "IAM Role ARN for the AWS Load Balancer Controller"
  value       = aws_iam_role.lbc.arn
}

output "helm_release_name" {
  description = "Helm release name"
  value       = helm_release.lbc.name
}
