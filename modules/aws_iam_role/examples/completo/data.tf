# Trust policy por web identity: só uma ServiceAccount do Kubernetes, com a
# audience do STS, assume a role.
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.issuer_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.issuer_host}:sub"
      values   = [var.subject]
    }
  }
}

# Policy inline: leitura de um único bucket.
data "aws_iam_policy_document" "ler_bucket" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::${var.bucket}/dados/relatorio.json"]
  }
}
