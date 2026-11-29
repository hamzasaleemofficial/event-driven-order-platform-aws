output "alarm_arn" {
  description = "ARN of the Lambda error alarm, if enabled"
  value       = var.enable_lambda_alarm ? module.lambda_error_alarm[0].cloudwatch_metric_alarm_arn : null
}

output "alarm_name" {
  description = "Name of the Lambda error alarm, if enabled"
  value       = var.enable_lambda_alarm ? module.lambda_error_alarm[0].cloudwatch_metric_alarm_id : null
}

output "sqs_dlq_alarm_arn" {
  description = "ARN of the SQS DLQ alarm, if enabled"
  value       = var.enable_sqs_dlq_alarm ? module.sqs_dlq_alarm[0].cloudwatch_metric_alarm_arn : null
}

output "sqs_dlq_alarm_name" {
  description = "Name of the SQS DLQ alarm, if enabled"
  value       = var.enable_sqs_dlq_alarm ? module.sqs_dlq_alarm[0].cloudwatch_metric_alarm_id : null
}

output "api_gateway_5xx_alarm_arn" {
  description = "ARN of the API Gateway 5xx alarm, if enabled"
  value       = var.enable_api_gateway_alarm ? module.api_gateway_5xx_alarm[0].cloudwatch_metric_alarm_arn : null
}

output "api_gateway_5xx_alarm_name" {
  description = "Name of the API Gateway 5xx alarm, if enabled"
  value       = var.enable_api_gateway_alarm ? module.api_gateway_5xx_alarm[0].cloudwatch_metric_alarm_id : null
}