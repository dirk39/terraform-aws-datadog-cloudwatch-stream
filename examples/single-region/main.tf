terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Variables
variable "datadog_api_key" {
  description = "Datadog API Key"
  type        = string
  sensitive   = true
}

variable "datadog_site" {
  description = "Datadog site (e.g., datadoghq.com, datadoghq.eu)"
  type        = string
  default     = "datadoghq.com"
}

# Reference: Default Statistics Configurations
# These are the default statistics configurations that were previously hardcoded in the module.
# You can customize these values or set statistics_configurations = [] to disable them.
locals {
  default_statistics_configurations = [
    {
      include_metrics = [
        {
          namespace   = "AWS/ApplicationELB"
          metric_name = "TargetResponseTime"
        }
      ]
      additional_statistics = ["p50", "p90", "p95", "p99"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/ELB"
          metric_name = "Latency"
        },
        {
          namespace   = "AWS/ELB"
          metric_name = "TargetResponseTime"
        }
      ]
      additional_statistics = ["p95", "p99"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/S3"
          metric_name = "FirstByteLatency"
        },
        {
          namespace   = "AWS/S3"
          metric_name = "TotalRequestLatency"
        }
      ]
      additional_statistics = ["p50", "p90", "p95", "p99", "p99.9"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/ApiGateway"
          metric_name = "IntegrationLatency"
        },
        {
          namespace   = "AWS/ApiGateway"
          metric_name = "Latency"
        }
      ]
      additional_statistics = ["p90", "p95", "p99"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/States"
          metric_name = "ExecutionTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "LambdaFunctionRunTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "LambdaFunctionScheduleTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "LambdaFunctionTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "ActivityRunTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "ActivityScheduleTime"
        },
        {
          namespace   = "AWS/States"
          metric_name = "ActivityTime"
        }
      ]
      additional_statistics = ["p95", "p99"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/Lambda"
          metric_name = "Duration"
        }
      ]
      additional_statistics = ["p50", "p80", "p95", "p99", "p99.9"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/Lambda"
          metric_name = "PostRuntimeExtensionsDuration"
        }
      ]
      additional_statistics = ["p50", "p99"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/AppSync"
          metric_name = "Latency"
        }
      ]
      additional_statistics = ["p90"]
    },
    {
      include_metrics = [
        {
          namespace   = "AWS/AppRunner"
          metric_name = "RequestLatency"
        }
      ]
      additional_statistics = ["p50", "p95", "p99"]
    }
  ]
}

# Deploy Datadog Metric Stream
module "datadog_metric_stream" {
  source = "../../"

  api_key = var.datadog_api_key
  dd_site = var.datadog_site

  # Optional: Configure namespace filtering
  filter_method = "Include" # or "Exclude"
  namespaces    = ["AWS/EC2", "AWS/Lambda", "AWS/S3"]

  # Optional: Configure statistics (using default reference values)
  # Leave empty [] to disable statistics configurations
  statistics_configurations = local.default_statistics_configurations
}

# Outputs
output "metric_stream_arn" {
  description = "ARN of the CloudWatch Metric Stream"
  value       = module.datadog_metric_stream.metric_stream_arn
}

output "firehose_stream_arn" {
  description = "ARN of the Kinesis Firehose delivery stream"
  value       = module.datadog_metric_stream.firehose_stream_arn
}

output "service_role_arn" {
  description = "ARN of the IAM role used by Kinesis Firehose"
  value       = module.datadog_metric_stream.service_role_arn
}

output "metric_stream_role_arn" {
  description = "ARN of the IAM role used by CloudWatch Metric Stream"
  value       = module.datadog_metric_stream.metric_stream_role_arn
}

