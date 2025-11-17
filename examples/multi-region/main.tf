terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# Configure providers for each region
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us_west_2"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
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

# Deploy to us-east-1 (creates IAM roles here)
module "datadog_metric_stream_us_east_1" {
  source = "../../"
  providers = {
    aws = aws.us_east_1
  }

  api_key = var.datadog_api_key
  dd_site = var.datadog_site

  # Optional: Configure namespace filtering
  filter_method = "Include"
  namespaces    = ["AWS/EC2", "AWS/Lambda", "AWS/S3"]

  # Optional: Configure statistics (using default reference values)
  statistics_configurations = local.default_statistics_configurations
}

# Deploy to us-west-2
# Note: IAM roles are global, so only the first region will create them successfully.
# Subsequent regions will use the same role names (created by the first region).
module "datadog_metric_stream_us_west_2" {
  source = "../../"
  providers = {
    aws = aws.us_west_2
  }

  api_key = var.datadog_api_key
  dd_site = var.datadog_site

  filter_method = "Include"
  namespaces    = ["AWS/EC2", "AWS/Lambda", "AWS/S3"]

  # Optional: Configure statistics (using default reference values)
  statistics_configurations = local.default_statistics_configurations

  # Optional: Use different role names to avoid conflicts, or let the first region create them
  # service_role_name            = "DatadogServiceRole"
  # metric_stream_role_name      = "DatadogMetricStreamRole"
}

# Deploy to eu-west-1
# Note: IAM roles are global, so only the first region will create them successfully.
# Subsequent regions will use the same role names (created by the first region).
module "datadog_metric_stream_eu_west_1" {
  source = "../../"
  providers = {
    aws = aws.eu_west_1
  }

  api_key = var.datadog_api_key
  dd_site = var.datadog_site

  filter_method = "Include"
  namespaces    = ["AWS/EC2", "AWS/Lambda", "AWS/S3"]

  # Optional: Configure statistics (using default reference values)
  statistics_configurations = local.default_statistics_configurations

  # Optional: Use different role names to avoid conflicts, or let the first region create them
  # service_role_name            = "DatadogServiceRole"
  # metric_stream_role_name      = "DatadogMetricStreamRole"
}

# Outputs
output "us_east_1_metric_stream_arn" {
  value = module.datadog_metric_stream_us_east_1.metric_stream_arn
}

output "us_west_2_metric_stream_arn" {
  value = module.datadog_metric_stream_us_west_2.metric_stream_arn
}

output "eu_west_1_metric_stream_arn" {
  value = module.datadog_metric_stream_eu_west_1.metric_stream_arn
}

