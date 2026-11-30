data "aws_organizations_organization" "this" {}

data "aws_organizations_organizational_unit" "alvo" {
  parent_id = data.aws_organizations_organization.this.roots[0].id
  name      = var.ou_name
}

data "aws_iam_policy_document" "restrict_regions" {
  statement {
    sid         = "DenyOutsideApprovedRegions"
    effect      = "Deny"
    not_actions = ["iam:*", "organizations:*", "sts:*", "support:*", "billing:*", "account:*"]
    resources   = ["*"]

    condition {
      test     = "StringNotEquals"
      variable = "aws:RequestedRegion"
      values   = var.allowed_regions
    }
  }
}
