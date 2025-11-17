output "service_role_arn" {
  description = "ARN of the IAM role used by Kinesis Firehose"
  value       = var.enabled && length(aws_iam_role.service_role) > 0 ? aws_iam_role.service_role[0].arn : null
}

output "metric_stream_role_arn" {
  description = "ARN of the IAM role used by CloudWatch Metric Stream"
  value       = var.enabled && length(aws_iam_role.metric_stream_role) > 0 ? aws_iam_role.metric_stream_role[0].arn : null
}

output "firehose_stream_arn" {
  description = "ARN of the Firehose delivery stream"
  value       = var.enabled ? (length(aws_kinesis_firehose_delivery_stream.datadog_metrics_stream) > 0 ? aws_kinesis_firehose_delivery_stream.datadog_metrics_stream[0].arn : null) : null
}

output "metric_stream_arn" {
  description = "ARN of the CloudWatch Metric Stream"
  value       = var.enabled ? (length(aws_cloudwatch_metric_stream.datadog_metrics_stream) > 0 ? aws_cloudwatch_metric_stream.datadog_metrics_stream[0].arn : null) : null
}

output "s3_backup_bucket_name" {
  description = "Name of the S3 backup bucket"
  value       = var.enabled ? (length(aws_s3_bucket.datadog_stream_backup) > 0 ? aws_s3_bucket.datadog_stream_backup[0].id : null) : null
}

output "log_group_name" {
  description = "Name of the CloudWatch Log Group"
  value       = var.enabled ? (length(aws_cloudwatch_log_group.datadog_stream_logs) > 0 ? aws_cloudwatch_log_group.datadog_stream_logs[0].name : null) : null
}

output "region" {
  description = "AWS region where resources are deployed"
  value       = data.aws_region.current.name
}

