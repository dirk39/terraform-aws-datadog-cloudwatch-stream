# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "datadog_metrics_stream" {
  count = var.enabled ? 1 : 0
  name  = "datadog-metrics-stream"

  destination = "http_endpoint"

  http_endpoint_configuration {
    url                = local.endpoint_url
    name               = "Event intake"
    access_key         = var.api_key
    buffering_size     = 4
    buffering_interval = 60
    retry_duration     = 60
    s3_backup_mode     = "FailedDataOnly"

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.datadog_stream_logs[0].name
      log_stream_name = aws_cloudwatch_log_stream.http_endpoint_delivery[0].name
    }

    s3_configuration {
      role_arn            = aws_iam_role.service_role[0].arn
      bucket_arn          = aws_s3_bucket.datadog_stream_backup[0].arn
      error_output_prefix = "datadog_stream"
      buffering_size      = 4
      buffering_interval  = 60
      compression_format  = "GZIP"

      cloudwatch_logging_options {
        enabled         = true
        log_group_name  = aws_cloudwatch_log_group.datadog_stream_logs[0].name
        log_stream_name = aws_cloudwatch_log_stream.s3_backup[0].name
      }
    }
  }

  tags = {
    Team            = "aws-integration"
    StreamAccountID = data.aws_caller_identity.current.account_id
  }
}

