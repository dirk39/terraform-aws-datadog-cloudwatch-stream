# IAM Role for Firehose Service (only created if not provided and enabled)
resource "aws_iam_role" "service_role" {
  count = var.enabled && var.service_role_arn == null ? 1 : 0
  name  = var.service_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "service_role_s3_policy" {
  count = var.enabled && var.service_role_arn == null ? 1 : 0
  name  = var.service_role_policy_name
  role  = aws_iam_role.service_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:AbortMultipartUpload",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:PutObject"
        ]
        Resource = [
          "arn:aws:s3:::${local.s3_bucket_pattern}",
          "arn:aws:s3:::${local.s3_bucket_pattern}/*"
        ]
      }
    ]
  })
}

# IAM Role for CloudWatch Metric Stream (only created if not provided and enabled)
resource "aws_iam_role" "metric_stream_role" {
  count       = var.enabled && var.metric_stream_role_arn == null ? 1 : 0
  name        = var.metric_stream_role_name
  description = "A metric stream role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "streams.metrics.cloudwatch.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "metric_stream_role_firehose_policy" {
  count = var.enabled && var.metric_stream_role_arn == null ? 1 : 0
  name  = var.metric_stream_role_policy_name
  role  = aws_iam_role.metric_stream_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "firehose:PutRecord",
          "firehose:PutRecordBatch"
        ]
        Resource = "arn:aws:firehose:*:${data.aws_caller_identity.current.account_id}:deliverystream/datadog-metrics-stream"
      }
    ]
  })
}

