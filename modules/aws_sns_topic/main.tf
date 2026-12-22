resource "aws_sns_topic" "this" {
  region = var.region

  name                 = var.name
  display_name         = var.display_name
  kms_master_key_id    = var.kms_master_key_id
  delivery_policy      = var.delivery_policy
  maximum_message_size = var.maximum_message_size
  signature_version    = var.signature_version
  tracing_config       = var.tracing_config

  fifo_topic                  = var.fifo_topic
  content_based_deduplication = var.content_based_deduplication
  fifo_throughput_scope       = var.fifo_throughput_scope
  archive_policy              = var.archive_policy

  application_success_feedback_role_arn    = try(var.delivery_logs["application"].success_role_arn, null)
  application_success_feedback_sample_rate = try(var.delivery_logs["application"].success_sample_rate, null)
  application_failure_feedback_role_arn    = try(var.delivery_logs["application"].failure_role_arn, null)

  firehose_success_feedback_role_arn    = try(var.delivery_logs["firehose"].success_role_arn, null)
  firehose_success_feedback_sample_rate = try(var.delivery_logs["firehose"].success_sample_rate, null)
  firehose_failure_feedback_role_arn    = try(var.delivery_logs["firehose"].failure_role_arn, null)

  http_success_feedback_role_arn    = try(var.delivery_logs["http"].success_role_arn, null)
  http_success_feedback_sample_rate = try(var.delivery_logs["http"].success_sample_rate, null)
  http_failure_feedback_role_arn    = try(var.delivery_logs["http"].failure_role_arn, null)

  lambda_success_feedback_role_arn    = try(var.delivery_logs["lambda"].success_role_arn, null)
  lambda_success_feedback_sample_rate = try(var.delivery_logs["lambda"].success_sample_rate, null)
  lambda_failure_feedback_role_arn    = try(var.delivery_logs["lambda"].failure_role_arn, null)

  sqs_success_feedback_role_arn    = try(var.delivery_logs["sqs"].success_role_arn, null)
  sqs_success_feedback_sample_rate = try(var.delivery_logs["sqs"].success_sample_rate, null)
  sqs_failure_feedback_role_arn    = try(var.delivery_logs["sqs"].failure_role_arn, null)

  tags = var.tags
}

resource "aws_sns_topic_policy" "this" {
  # Mesma região do tópico: sem isso, a policy iria para a região do provider.
  region = var.region

  arn    = aws_sns_topic.this.arn
  policy = data.aws_iam_policy_document.this.json
}
