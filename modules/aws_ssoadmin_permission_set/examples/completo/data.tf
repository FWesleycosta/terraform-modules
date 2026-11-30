data "aws_ssoadmin_instances" "this" {}

data "aws_iam_policy_document" "inline" {
  statement {
    sid       = "AssumeOrgAccessRole"
    actions   = ["sts:AssumeRole"]
    resources = ["arn:aws:iam::*:role/OrganizationAccountAccessRole"]
  }
}
