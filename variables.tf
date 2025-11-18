variable "enabled" {
  description = "Enable or disable the creation of resources"
  type        = bool
  default     = true
}

variable "api_key" {
  description = "Your Datadog API Key (required when enabled is true)"
  type        = string
  sensitive   = true
  default     = ""
  validation {
    condition     = length(var.api_key) > 0
    error_message = "ApiKey is required when enabled is true"
  }
}

variable "filter_method" {
  description = "\"Include\" for an inclusion filter or \"Exclude\" for an exclusion filter for the following namespaces."
  type        = string
  default     = "Include"
  validation {
    condition     = contains(["Include", "Exclude"], var.filter_method)
    error_message = "FilterMethod must be either 'Include' or 'Exclude'"
  }
}

variable "namespaces" {
  description = "List of namespaces to use for filtering. Leave empty if you do not need to filter by namespace."
  type        = list(string)
  default     = []
}

variable "dd_site" {
  description = "Define your Datadog Site to send data to. For example, datadoghq.eu, us5.datadoghq.com, or ap1.datadoghq.com"
  type        = string
  default     = "datadoghq.com"
  validation {
    condition     = length(var.dd_site) > 0
    error_message = "DdSite is required"
  }
}


variable "statistics_configurations" {
  description = "List of statistics configurations for the metric stream. Each configuration specifies metrics and additional statistics to include."
  type = list(object({
    include_metrics = list(object({
      namespace   = string
      metric_name = string
    }))
    additional_statistics = list(string)
  }))
  default = []
}

variable "s3_backup_bucket_name" {
  description = "Name of the S3 bucket for backing up failed Firehose deliveries. If not provided, defaults to datadog-aws-metric-stream-backup-{account-id}-{region}"
  type        = string
  default     = null
}

variable "service_role_name" {
  description = "Name of the IAM role for Kinesis Firehose service"
  type        = string
  default     = "DatadogServiceRole"
}

variable "service_role_policy_name" {
  description = "Name of the IAM policy attached to the service role for S3 access"
  type        = string
  default     = "datadog_stream_s3_policy"
}

variable "metric_stream_role_name" {
  description = "Name of the IAM role for CloudWatch Metric Stream"
  type        = string
  default     = "DatadogMetricStreamRole"
}

variable "metric_stream_role_policy_name" {
  description = "Name of the IAM policy attached to the metric stream role for Firehose access"
  type        = string
  default     = "datadog_stream_firehose_policy"
}

variable "log_group_name" {
  description = "Name of the CloudWatch Log Group for Firehose delivery logs"
  type        = string
  default     = "datadog-metric-stream"
}

variable "metric_stream_name" {
  description = "Name of the CloudWatch Metric Stream and Kinesis Firehose delivery stream"
  type        = string
  default     = "datadog-metrics-stream"
}

