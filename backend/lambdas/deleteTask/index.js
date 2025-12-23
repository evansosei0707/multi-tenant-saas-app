const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, DeleteCommand } = require('@aws-sdk/lib-dynamodb');

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.TABLE_NAME;

/**
 * Lambda handler for deleting a task
 * Enforces tenant isolation by using conditional delete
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
    
    // DEBUG: Log the keys we are about to use
    console.log('DEBUG: Attempting to delete with keys:', {
      tenant_id: `tenant#${tenantId}`,
      task_id: taskId
    });

    // DEBUG: First verify if the item exists and what the tenant_id is
    const { GetCommand } = require('@aws-sdk/lib-dynamodb');
    const getCommand = new GetCommand({
      TableName: TABLE_NAME,
      Key: {
        tenant_id: `tenant#${tenantId}`,
        task_id: taskId
      }
    });

    const existingItem = await docClient.send(getCommand);
    console.log('DEBUG: Existing Item found:', JSON.stringify(existingItem.Item || 'NOT FOUND', null, 2));

    if (!existingItem.Item) {
      console.log('DEBUG: Item does not exist with these keys');
    } else if (existingItem.Item.tenant_id !== `tenant#${tenantId}`) {
      console.log(`DEBUG: Tenant mismatch! Record has ${existingItem.Item.tenant_id}, Token has tenant#${tenantId}`);
    } else {
      console.log('DEBUG: Item exists and tenant matches. Conditional delete *should* work.');
    }

    // Delete task with conditional check for tenant ownership
    const command = new DeleteCommand({
      TableName: TABLE_NAME,
      Key: {
        tenant_id: `tenant#${tenantId}`,
        task_id: taskId
      },
      ConditionExpression: 'tenant_id = :tenantId',
      ExpressionAttributeValues: {
        ':tenantId': `tenant#${tenantId}`
      }
    });
    
    await docClient.send(command);
    
    console.log('Task deleted successfully:', taskId);
    
    return {
      statusCode: 204,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: ''
    };
    
  } catch (error) {
    console.error('Error deleting task:', error);
    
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
