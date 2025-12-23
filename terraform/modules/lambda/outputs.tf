# Create Task Function
output "create_task_function_name" {
  description = "Create Task Lambda function name"
  value       = aws_lambda_function.create_task.function_name
}

output "create_task_function_arn" {
  description = "Create Task Lambda function ARN"
  value       = aws_lambda_function.create_task.arn
}

output "create_task_invoke_arn" {
  description = "Create Task Lambda invoke ARN"
  value       = aws_lambda_function.create_task.invoke_arn
}

# Get Tasks Function
output "get_tasks_function_name" {
  description = "Get Tasks Lambda function name"
  value       = aws_lambda_function.get_tasks.function_name
}

output "get_tasks_function_arn" {
  description = "Get Tasks Lambda function ARN"
  value       = aws_lambda_function.get_tasks.arn
}

output "get_tasks_invoke_arn" {
  description = "Get Tasks Lambda invoke ARN"
  value       = aws_lambda_function.get_tasks.invoke_arn
}

# Update Task Function
output "update_task_function_name" {
  description = "Update Task Lambda function name"
  value       = aws_lambda_function.update_task.function_name
}

output "update_task_function_arn" {
  description = "Update Task Lambda function ARN"
  value       = aws_lambda_function.update_task.arn
}

output "update_task_invoke_arn" {
  description = "Update Task Lambda invoke ARN"
  value       = aws_lambda_function.update_task.invoke_arn
}

# Delete Task Function
output "delete_task_function_name" {
  description = "Delete Task Lambda function name"
  value       = aws_lambda_function.delete_task.function_name
}

output "delete_task_function_arn" {
  description = "Delete Task Lambda function ARN"
  value       = aws_lambda_function.delete_task.arn
}

output "delete_task_invoke_arn" {
  description = "Delete Task Lambda invoke ARN"
  value       = aws_lambda_function.delete_task.invoke_arn
}
