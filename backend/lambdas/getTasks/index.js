const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, QueryCommand } = require('@aws-sdk/lib-dynamodb');

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.TABLE_NAME;

/**
 * Lambda handler for getting all tasks for a tenant
 * Enforces tenant isolation by querying only with tenant_id from JWT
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
    
    // Query DynamoDB by tenant_id
    const command = new QueryCommand({
      TableName: TABLE_NAME,
      KeyConditionExpression: 'tenant_id = :tenantId',
      ExpressionAttributeValues: {
        ':tenantId': `tenant#${tenantId}`
      }
    });
    
    const result = await docClient.send(command);
    
    console.log(`Retrieved ${result.Items?.length || 0} tasks for tenant: ${tenantId}`);
    
    return {
      statusCode: 200,
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*'
      },
      body: JSON.stringify({
        tasks: result.Items || [],
        count: result.Items?.length || 0
      })
    };
    
  } catch (error) {
    console.error('Error getting tasks:', error);
    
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
