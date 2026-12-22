data "aws_caller_identity" "atual" {}

data "aws_partition" "atual" {}

data "aws_iam_policy_document" "publicar" {
  statement {
    sid       = "PublicacaoPelaConta"
    actions   = ["sns:Publish"]
    resources = [module.aws_sns_topic.arn]

    principals {
      type        = "AWS"
      identifiers = ["arn:${data.aws_partition.atual.partition}:iam::${data.aws_caller_identity.atual.account_id}:root"]
    }
  }
}
