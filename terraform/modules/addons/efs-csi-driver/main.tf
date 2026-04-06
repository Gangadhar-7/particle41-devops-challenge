locals {
  oidc_issuer = replace(var.oidc_provider_arn, "/^arn:aws:iam::\\d+:oidc-provider\\//", "")
}

data "http" "efs_csi_iam_policy" {
  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-efs-csi-driver/master/docs/iam-policy-example.json"
  request_headers = {
    Accept = "application/json"
  }
}

resource "aws_iam_policy" "efs_csi" {
  name        = "${var.cluster_name}-EFS-CSI-Driver-Policy"
  description = "IAM policy for EFS CSI Driver"
  policy      = data.http.efs_csi_iam_policy.response_body
}

resource "aws_iam_role" "efs_csi" {
  name = "${var.cluster_name}-efs-csi-iam-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRoleWithWebIdentity"
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Condition = {
        StringEquals = {
          "${local.oidc_issuer}:sub" = "system:serviceaccount:kube-system:efs-csi-controller-sa"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "efs_csi" {
  policy_arn = aws_iam_policy.efs_csi.arn
  role       = aws_iam_role.efs_csi.name
}

resource "helm_release" "efs_csi" {
  depends_on = [aws_iam_role_policy_attachment.efs_csi]

  name       = "aws-efs-csi-driver"
  repository = "https://kubernetes-sigs.github.io/aws-efs-csi-driver"
  chart      = "aws-efs-csi-driver"
  namespace  = "kube-system"

  values = [yamlencode({
    image = {
      repository = "602401143452.dkr.ecr.${var.region}.amazonaws.com/eks/aws-efs-csi-driver"
    }
    controller = {
      serviceAccount = {
        create = true
        name   = "efs-csi-controller-sa"
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.efs_csi.arn
        }
      }
    }
  })]
}
