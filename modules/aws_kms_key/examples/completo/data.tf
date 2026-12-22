data "aws_caller_identity" "atual" {}

data "aws_iam_policy_document" "alarmes" {
  # Em policy de chave KMS, "*" em resources significa a própria chave.
  statement {
    sid       = "UsoPeloCloudWatch"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.atual.account_id]
    }
  }
}
