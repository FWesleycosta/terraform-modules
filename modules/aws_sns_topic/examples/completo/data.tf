data "aws_caller_identity" "atual" {}

data "aws_partition" "atual" {}

data "aws_iam_policy_document" "confianca_sns" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.atual.account_id]
    }
  }
}

data "aws_iam_policy_document" "logs_de_entrega" {
  statement {
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:PutMetricFilter",
      "logs:PutRetentionPolicy",
    ]

    # O SNS grava os sucessos em sns/<região>/<conta>/<tópico> e as falhas no mesmo nome com /Failure.
    resources = [
      "${local.log_group_arn}:*",
      "${local.log_group_arn}/Failure:*",
    ]
  }
}
