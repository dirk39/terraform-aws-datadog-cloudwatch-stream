# Datadog AWS Metric Stream Terraform Module

This Terraform module deploys Datadog AWS Metric Streams to send CloudWatch metrics to Datadog. It is a translation of the CloudFormation templates provided by Datadog.

## Features

- Creates IAM roles for Firehose and CloudWatch Metric Streams
- Deploys Kinesis Firehose delivery stream with HTTP endpoint configuration
- Creates CloudWatch Metric Stream with OpenTelemetry format
- Configures S3 backup bucket for failed deliveries
- Sets up CloudWatch Log Groups for monitoring
- Supports namespace filtering (include/exclude)
- Configures additional statistics for specific AWS services

## Usage

### Single Region

```hcl
module "datadog_metric_stream" {
  source = "./datadog-metric-stream"

  api_key = "your-datadog-api-key"
  dd_site = "datadoghq.com"  # or datadoghq.eu, us5.datadoghq.com, etc.

  # Optional: Configure namespace filtering
  filter_method = "Include"  # or "Exclude"
  namespaces    = ["AWS/EC2", "AWS/Lambda", "AWS/S3"]
}

provider "aws" {
  region = "us-east-1"
}
```

### Disable Module (Conditional Deployment)

```hcl
module "datadog_metric_stream" {
  source = "./datadog-metric-stream"

  enabled = false  # Disables all resource creation
  # api_key not required when enabled = false
}
```

### Multiple Regions

To deploy to multiple regions, call the module multiple times with different provider configurations:

```hcl
# Provider for us-east-1
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# Provider for us-west-2
provider "aws" {
  alias  = "us_west_2"
  region = "us-west-2"
}

# Deploy to us-east-1
module "datadog_metric_stream_us_east_1" {
  source = "./datadog-metric-stream"
  providers = {
    aws = aws.us_east_1
  }

  api_key = "your-datadog-api-key"
  dd_site = "datadoghq.com"
}

# Deploy to us-west-2
module "datadog_metric_stream_us_west_2" {
  source = "./datadog-metric-stream"
  providers = {
    aws = aws.us_west_2
  }

  api_key = "your-datadog-api-key"
  dd_site = "datadoghq.com"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| enabled | Enable or disable the creation of resources | `bool` | `true` | no |
| api_key | Your Datadog API Key (required when enabled is true) | `string` | `""` | no |
| dd_site | Define your Datadog Site to send data to. For example, datadoghq.eu, us5.datadoghq.com, or ap1.datadoghq.com | `string` | `"datadoghq.com"` | no |
| filter_method | "Include" for an inclusion filter or "Exclude" for an exclusion filter for the following namespaces | `string` | `"Include"` | no |
| namespaces | List of namespaces to use for filtering. Leave empty if you do not need to filter by namespace | `list(string)` | `[]` | no |
| statistics_configurations | List of statistics configurations for the metric stream. Each configuration specifies metrics and additional statistics to include | `list(object({...}))` | `[]` | no |
| s3_backup_bucket_name | Name of the S3 bucket for backing up failed Firehose deliveries. If not provided, defaults to `datadog-aws-metric-stream-backup-{account-id}-{region}` | `string` | `null` | no |
| service_role_name | Name of the IAM role for Kinesis Firehose service | `string` | `"DatadogServiceRole"` | no |
| service_role_policy_name | Name of the IAM policy attached to the service role for S3 access | `string` | `"datadog_stream_s3_policy"` | no |
| metric_stream_role_name | Name of the IAM role for CloudWatch Metric Stream | `string` | `"DatadogMetricStreamRole"` | no |
| metric_stream_role_policy_name | Name of the IAM policy attached to the metric stream role for Firehose access | `string` | `"datadog_stream_firehose_policy"` | no |
| log_group_name | Name of the CloudWatch Log Group for Firehose delivery logs | `string` | `"datadog-metric-stream"` | no |
| metric_stream_name | Name of the CloudWatch Metric Stream and Kinesis Firehose delivery stream | `string` | `"datadog-metrics-stream"` | no |

## Outputs

| Name | Description |
|------|-------------|
| service_role_arn | ARN of the IAM role used by Kinesis Firehose |
| metric_stream_role_arn | ARN of the IAM role used by CloudWatch Metric Stream |
| firehose_stream_arn | ARN of the Firehose delivery stream |
| metric_stream_arn | ARN of the CloudWatch Metric Stream |
| s3_backup_bucket_name | Name of the S3 backup bucket |
| log_group_name | Name of the CloudWatch Log Group |
| region | AWS region where resources are deployed |

## Resources Created

- **IAM Roles**:
  - `DatadogServiceRole` - Used by Kinesis Firehose for S3 access
  - `DatadogMetricStreamRole` - Used by CloudWatch Metric Stream for Firehose access

- **CloudWatch**:
  - Log Group: Configurable via `log_group_name` variable (defaults to `datadog-metric-stream`, 14-day retention)
  - Log Streams: `http_endpoint_delivery`, `s3_backup`
  - Metric Stream: Configurable via `metric_stream_name` variable (defaults to `datadog-metrics-stream`, OpenTelemetry 0.7 format)

- **Kinesis Firehose**:
  - Delivery Stream: Configurable via `metric_stream_name` variable (defaults to `datadog-metrics-stream`)
  - HTTP endpoint configuration pointing to Datadog
  - S3 backup for failed deliveries

- **S3**:
  - Backup bucket: Configurable via `s3_backup_bucket_name` variable (defaults to `datadog-aws-metric-stream-backup-{account-id}-{region}`)
  - Server-side encryption with KMS
  - Public access blocked

## Supported Datadog Sites

- `datadoghq.com` (US1 - default)
- `datadoghq.eu` (EU)
- `us3.datadoghq.com` (US3)
- `us5.datadoghq.com` (US5)
- `ap1.datadoghq.com` (AP1)
- `ap2.datadoghq.com` (AP2)
- `datad0g.com` (US1 alternative)

## Additional Statistics

The module automatically configures additional statistics (percentiles) for the following AWS services:

- **Application Load Balancer**: p50, p90, p95, p99 for TargetResponseTime
- **Classic Load Balancer**: p95, p99 for Latency and TargetResponseTime
- **S3**: p50, p90, p95, p99, p99.9 for FirstByteLatency and TotalRequestLatency
- **API Gateway**: p90, p95, p99 for IntegrationLatency and Latency
- **Step Functions**: p95, p99 for ExecutionTime and related metrics
- **Lambda**: p50, p80, p95, p99, p99.9 for Duration; p50, p99 for PostRuntimeExtensionsDuration
- **AppSync**: p90 for Latency
- **App Runner**: p50, p95, p99 for RequestLatency

## Notes

- **Enabled Variable**: Set `enabled = false` to disable all resource creation. When disabled, all outputs will return `null`. This is useful for conditionally deploying the module based on environment or feature flags.
- **IAM Roles**: IAM roles are created automatically when `enabled = true`. For multi-region deployments, each region will create its own roles (IAM roles are global, so they can be used across regions within the same account).
- For multi-region deployments, you need to call the module multiple times with different provider configurations
- The S3 backup bucket name is configurable via the `s3_backup_bucket_name` variable. If not provided, it defaults to `datadog-aws-metric-stream-backup-{account-id}-{region}` to ensure uniqueness
- Namespace filtering supports any number of namespaces via the `namespaces` list variable

## Differences from CloudFormation

This Terraform module does not include:
- CloudFormation StackSet administration and execution roles (as requested)
- CloudFormation StackSet resource itself

The module creates the same infrastructure resources as the CloudFormation template, but uses Terraform's native multi-region support through provider aliases instead of CloudFormation StackSets.

