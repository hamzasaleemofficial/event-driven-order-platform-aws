variable "lambda_function_name" {
  description = "Name of the Lambda function to monitor"
  type        = string
  default     = null
}

variable "sqs_dlq_name" {
  description = "Name of the SQS dead-letter queue to monitor"
  type        = string
  default     = null
}

variable "api_gateway_id" {
  description = "ID of the API Gateway HTTP API to monitor"
  type        = string
  default     = null
}

variable "api_gateway_stage" {
  description = "Stage name of the API Gateway HTTP API"
  type        = string
  default     = "$default"
}

variable "alarm_sns_topic_arn" {
  description = "SNS topic ARN for CloudWatch alarm notifications"
  type        = string
  default     = null
}

variable "enable_lambda_alarm" {
  description = "Whether to create the Lambda error alarm"
  type        = bool
  default     = false
}

variable "enable_sqs_dlq_alarm" {
  description = "Whether to create the SQS DLQ alarm"
  type        = bool
  default     = false
}

variable "enable_api_gateway_alarm" {
  description = "Whether to create the API Gateway 5xx alarm"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to monitoring resources"
  type        = map(string)
  default     = {}
}