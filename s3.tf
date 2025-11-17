# S3 Bucket for backing up failed Firehose deliveries
resource "aws_s3_bucket" "datadog_stream_backup" {
  count  = var.enabled ? 1 : 0
  bucket = local.s3_bucket_name
}

resource "aws_s3_bucket_server_side_encryption_configuration" "datadog_stream_backup" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.datadog_stream_backup[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "datadog_stream_backup" {
  count                   = var.enabled ? 1 : 0
  bucket                  = aws_s3_bucket.datadog_stream_backup[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

