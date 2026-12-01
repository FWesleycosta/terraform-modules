# Trust policy que uma role usaria para aceitar tokens deste issuer.
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.aws_iam_openid_connect_provider.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.aws_iam_openid_connect_provider.issuer_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.aws_iam_openid_connect_provider.issuer_host}:sub"
      values   = [var.subject]
    }
  }
}
