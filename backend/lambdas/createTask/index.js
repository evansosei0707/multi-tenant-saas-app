const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, PutCommand } = require('@aws-sdk/lib-dynamodb');
const { randomUUID } = require('crypto');

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.TABLE_NAME;

/**
 * Lambda handler for creating a new task
 * Enforces tenant isolation by extracting tenant_id from Cognito JWT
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
    
    // Parse request body
    const body = JSON.parse(event.body || '{}');
    const { title, description, status } = body;
    
    // Validate required fields
    if (!title) {
      return {
        statusCode: 400,
        headers: {
          'Content-Type': 'application/json',
          'Access-Control-Allow-Origin': '*'
        },
        body: JSON.stringify({
          error: 'Validation Error',
          message: 'Title is required'
        })
      };
    }
    
    // Generate unique task ID
    const taskId = `task#${randomUUID()}`;
    const timestamp = new Date().toISOString();
    
    // Create task item
    const task = {
      tenant_id: `tenant#${tenantId}`,
      task_id: taskId,
      title: title,
      description: description || '',
      status: status || 'OPEN',
      created_at: timestamp,
      updated_at: timestamp
    };
    
    // Store in DynamoDB
    const command = new PutCommand({
      TableName: TABLE_NAME,
      Item: task
    });
    
    await docClient.send(command);
    
    console.log('Task created successfully:', task);
    
    return {
      statusCode: 201,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        message: 'Task created successfully',
        task: task
      })
    };
    
  } catch (error) {
    console.error('Error creating task:', error);
    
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
