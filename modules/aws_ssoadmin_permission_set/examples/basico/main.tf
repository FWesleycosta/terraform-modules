# Permission set só com uma policy gerenciada pela AWS, sem vínculos de conta.

module "aws_ssoadmin_permission_set" {
  source = "../.."

  instance_arn        = one(data.aws_ssoadmin_instances.this.arns)
  name                = var.name
  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]

  tags = var.tags
}
