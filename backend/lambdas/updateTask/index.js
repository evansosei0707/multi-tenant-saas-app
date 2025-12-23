const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, UpdateCommand } = require('@aws-sdk/lib-dynamodb');

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.TABLE_NAME;

/**
 * Lambda handler for updating a task
 * Enforces tenant isolation by using conditional update
 */
exports.handler = async (event) => {
  console.log('Event:', JSON.stringify(event, null, 2));
  
  try {
    // Extract tenant_id from Cognito JWT claims
    const tenantId = event.requestContext?.authorizer?.claims?.['custom:tenant_id'];
    
    if (!tenantId) {
      return {
        statusCode: 401,
        headers: {
          'Content-Type': 'application/json',
          'Access-Control-Allow-Origin': '*'
        },
        body: JSON.stringify({
          error: 'Unauthorized',
          message: 'Tenant ID not found in JWT claims'
        })
      };
    }
    
    // Extract task ID from path parameters
    const rawTaskId = event.pathParameters?.taskId;
    const taskId = rawTaskId ? decodeURIComponent(rawTaskId) : null;
    
    if (!taskId) {
      return {
        statusCode: 400,
        headers: {
          'Content-Type': 'application/json',
          'Access-Control-Allow-Origin': '*'
        },
        body: JSON.stringify({
          error: 'Validation Error',
          message: 'Task ID is required'
        })
      };
    }
    
    // Parse request body
    const body = JSON.parse(event.body || '{}');
    const { title, description, status } = body;
    
    // Build update expression
    let updateExpression = 'SET updated_at = :updated_at';
    const expressionAttributeValues = {
      ':updated_at': new Date().toISOString(),
      ':tenantId': `tenant#${tenantId}`
    };
    
    if (title !== undefined) {
      updateExpression += ', title = :title';
      expressionAttributeValues[':title'] = title;
    }
    
    if (description !== undefined) {
      updateExpression += ', description = :description';
      expressionAttributeValues[':description'] = description;
    }
    
    if (status !== undefined) {
      updateExpression += ', #status = :status';
      expressionAttributeValues[':status'] = status;
    }
    
    // Update task with conditional check for tenant ownership
    const command = new UpdateCommand({
      TableName: TABLE_NAME,
      Key: {
        tenant_id: `tenant#${tenantId}`,
        task_id: taskId
      },
      UpdateExpression: updateExpression,
      ExpressionAttributeValues: expressionAttributeValues,
      ExpressionAttributeNames: status !== undefined ? { '#status': 'status' } : undefined,
      ConditionExpression: 'tenant_id = :tenantId',
      ReturnValues: 'ALL_NEW'
    });
    
    const result = await docClient.send(command);
    
    console.log('Task updated successfully:', result.Attributes);
    
    return {
      statusCode: 200,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        message: 'Task updated successfully',
        task: result.Attributes
      })
    };
    
  } catch (error) {
    console.error('Error updating task:', error);
    
    // Handle conditional check failure (task doesn't belong to tenant)
    if (error.name === 'ConditionalCheckFailedException') {
      return {
        statusCode: 404,
        headers: {
          'Content-Type': 'application/json',
          'Access-Control-Allow-Origin': '*'
        },
        body: JSON.stringify({
          error: 'Not Found',
          message: 'Task not found or does not belong to your tenant'
        })
      };
    }
    
    return {
      statusCode: 500,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        error: 'Internal Server Error',
        message: error.message
      })
    };
  }
};
