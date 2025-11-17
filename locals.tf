# Local values for Datadog site endpoint mapping
locals {
  dd_site_endpoints = {
    "datad0g.com"       = "https://awsmetrics-http-intake.datad0g.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "datadoghq.eu"      = "https://awsmetrics-intake.datadoghq.eu/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "us3.datadoghq.com" = "https://awsmetrics-intake.us3.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "us5.datadoghq.com" = "https://awsmetrics-intake.us5.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "ap1.datadoghq.com" = "https://awsmetrics-intake.ap1.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "ap2.datadoghq.com" = "https://awsmetrics-intake.ap2.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
    "datadoghq.com"     = "https://awsmetrics-intake.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose"
  }

  endpoint_url = lookup(local.dd_site_endpoints, var.dd_site, "https://awsmetrics-intake.datadoghq.com/api/v2/awsmetrics?dd-protocol=aws-kinesis-firehose")

  # Build namespace filters based on filter method
  namespace_filters = var.filter_method == "Include" ? toset(var.namespaces) : []
  exclude_filters   = var.filter_method == "Exclude" ? toset(var.namespaces) : []

  # Determine bucket name - use provided name or default pattern
  s3_bucket_name = var.s3_backup_bucket_name != null ? var.s3_backup_bucket_name : "datadog-aws-metric-stream-backup-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.name}"

  # For IAM policy: if custom bucket name provided, use exact name; otherwise use pattern with wildcard for region
  s3_bucket_pattern = var.s3_backup_bucket_name != null ? var.s3_backup_bucket_name : "datadog-aws-metric-stream-backup-${data.aws_caller_identity.current.account_id}-*"

  # Local values for role ARNs
  service_role_arn       = var.enabled ? (var.service_role_arn != null ? var.service_role_arn : (length(aws_iam_role.service_role) > 0 ? aws_iam_role.service_role[0].arn : "")) : ""
  metric_stream_role_arn = var.enabled ? (var.metric_stream_role_arn != null ? var.metric_stream_role_arn : (length(aws_iam_role.metric_stream_role) > 0 ? aws_iam_role.metric_stream_role[0].arn : "")) : ""
}

