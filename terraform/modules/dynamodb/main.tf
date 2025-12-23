# DynamoDB Table for Tasks
resource "aws_dynamodb_table" "tasks" {
  name           = "${var.project_name}-${var.environment}-tasks"
  billing_mode   = "PAY_PER_REQUEST"  # On-demand capacity
  hash_key       = "tenant_id"
  range_key      = "task_id"

  # Partition Key (tenant isolation)
  attribute {
    name = "tenant_id"
    type = "S"
  }

  # Sort Key (task identifier)
  attribute {
    name = "task_id"
    type = "S"
  }

  # Enable server-side encryption
  server_side_encryption {
    enabled = true
  }

  # Enable point-in-time recovery
  point_in_time_recovery {
    enabled = true
  }

  # TTL configuration (optional - for auto-cleanup)
  ttl {
    enabled        = false
    attribute_name = ""
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-tasks-table"
    }
  )
}
