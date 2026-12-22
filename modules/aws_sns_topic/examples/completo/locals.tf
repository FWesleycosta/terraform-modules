locals {
  topico_padrao_name = "${var.name_prefix}-eventos"

  log_group_arn = "arn:${data.aws_partition.atual.partition}:logs:${var.region}:${data.aws_caller_identity.atual.account_id}:log-group:sns/${var.region}/${data.aws_caller_identity.atual.account_id}/${local.topico_padrao_name}"
}
