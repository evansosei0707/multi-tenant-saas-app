# IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_exec" {
  name = "${var.project_name}-${var.environment}-lambda-exec-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for DynamoDB Access
resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "${var.project_name}-${var.environment}-lambda-dynamodb-policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = var.dynamodb_table_arn
      }
    ]
  })
}

# IAM Policy for CloudWatch Logs
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "create_task" {
  name              = "/aws/lambda/${var.project_name}-${var.environment}-createTask"
  retention_in_days = 7
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "get_tasks" {
  name              = "/aws/lambda/${var.project_name}-${var.environment}-getTasks"
  retention_in_days = 7
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "update_task" {
  name              = "/aws/lambda/${var.project_name}-${var.environment}-updateTask"
  retention_in_days = 7
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "delete_task" {
  name              = "/aws/lambda/${var.project_name}-${var.environment}-deleteTask"
  retention_in_days = 7
  tags              = var.tags
}

# Archive Lambda function code
data "archive_file" "create_task" {
  type        = "zip"
  source_dir  = "${path.root}/../backend/lambdas/createTask"
  output_path = "${path.root}/../backend/lambdas/createTask.zip"
}

data "archive_file" "get_tasks" {
  type        = "zip"
  source_dir  = "${path.root}/../backend/lambdas/getTasks"
  output_path = "${path.root}/../backend/lambdas/getTasks.zip"
}

data "archive_file" "update_task" {
  type        = "zip"
  source_dir  = "${path.root}/../backend/lambdas/updateTask"
  output_path = "${path.root}/../backend/lambdas/updateTask.zip"
}

data "archive_file" "delete_task" {
  type        = "zip"
  source_dir  = "${path.root}/../backend/lambdas/deleteTask"
  output_path = "${path.root}/../backend/lambdas/deleteTask.zip"
}

# Lambda Functions
resource "aws_lambda_function" "create_task" {
  filename         = data.archive_file.create_task.output_path
  function_name    = "${var.project_name}-${var.environment}-createTask"
  role            = aws_iam_role.lambda_exec.arn
  handler         = "index.handler"
  source_code_hash = data.archive_file.create_task.output_base64sha256
  runtime         = "nodejs20.x"
  timeout         = 10
  memory_size     = 256

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.create_task,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = var.tags
}

resource "aws_lambda_function" "get_tasks" {
  filename         = data.archive_file.get_tasks.output_path
  function_name    = "${var.project_name}-${var.environment}-getTasks"
  role            = aws_iam_role.lambda_exec.arn
  handler         = "index.handler"
  source_code_hash = data.archive_file.get_tasks.output_base64sha256
  runtime         = "nodejs20.x"
  timeout         = 10
  memory_size     = 256

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.get_tasks,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = var.tags
}

resource "aws_lambda_function" "update_task" {
  filename         = data.archive_file.update_task.output_path
  function_name    = "${var.project_name}-${var.environment}-updateTask"
  role            = aws_iam_role.lambda_exec.arn
  handler         = "index.handler"
  source_code_hash = data.archive_file.update_task.output_base64sha256
  runtime         = "nodejs20.x"
  timeout         = 10
  memory_size     = 256

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.update_task,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = var.tags
}

resource "aws_lambda_function" "delete_task" {
  filename         = data.archive_file.delete_task.output_path
  function_name    = "${var.project_name}-${var.environment}-deleteTask"
  role            = aws_iam_role.lambda_exec.arn
  handler         = "index.handler"
  source_code_hash = data.archive_file.delete_task.output_base64sha256
  runtime         = "nodejs20.x"
  timeout         = 10
  memory_size     = 256

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.delete_task,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = var.tags
}
