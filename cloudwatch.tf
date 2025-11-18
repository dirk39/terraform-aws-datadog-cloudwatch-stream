# CloudWatch Log Group and Log Streams
resource "aws_cloudwatch_log_group" "datadog_stream_logs" {
  count             = var.enabled ? 1 : 0
  name              = var.log_group_name
  retention_in_days = 14
}

resource "aws_cloudwatch_log_stream" "http_endpoint_delivery" {
  count          = var.enabled ? 1 : 0
  name           = "http_endpoint_delivery"
  log_group_name = aws_cloudwatch_log_group.datadog_stream_logs[0].name
}

resource "aws_cloudwatch_log_stream" "s3_backup" {
  count          = var.enabled ? 1 : 0
  name           = "s3_backup"
  log_group_name = aws_cloudwatch_log_group.datadog_stream_logs[0].name
}

# CloudWatch Metric Stream
resource "aws_cloudwatch_metric_stream" "datadog_metrics_stream" {
  count         = var.enabled ? 1 : 0
  name          = var.metric_stream_name
  firehose_arn  = aws_kinesis_firehose_delivery_stream.datadog_metrics_stream[0].arn
  role_arn      = aws_iam_role.metric_stream_role[0].arn
  output_format = "opentelemetry0.7"

  dynamic "include_filter" {
    for_each = local.namespace_filters
    content {
      namespace = include_filter.value
    }
  }

  dynamic "exclude_filter" {
    for_each = local.exclude_filters
    content {
      namespace = exclude_filter.value
    }
  }

  dynamic "statistics_configuration" {
    for_each = var.statistics_configurations
    content {
      dynamic "include_metric" {
        for_each = statistics_configuration.value.include_metrics
        content {
          namespace   = include_metric.value.namespace
          metric_name = include_metric.value.metric_name
        }
      }
      additional_statistics = statistics_configuration.value.additional_statistics
    }
  }
}

