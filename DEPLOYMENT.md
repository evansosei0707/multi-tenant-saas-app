# 🚀 Multi-Tenant SaaS Application - Deployment Guide

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0
- Node.js >= 18.x
- npm or yarn

---

## 📋 Step-by-Step Deployment

### Phase 1: Infrastructure Deployment

#### 1. Configure Terraform Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update:
- `cognito_domain_prefix`: Must be globally unique (e.g., `my-saas-app-12345`)
- `project_name`: Your project name
- `aws_region`: Your preferred region

#### 2. Install Lambda Dependencies

Navigate to each Lambda function directory and install dependencies:

```bash
cd ../backend/lambdas/createTask
npm install

cd ../getTasks
npm install

cd ../updateTask
npm install

cd ../deleteTask
npm install
```

#### 3. Initialize and Deploy Infrastructure

```bash
cd ../../../terraform
terraform init
terraform plan
terraform apply
```

**Important**: Save the outputs! You'll need them for frontend configuration.

```bash
terraform output > outputs.txt
```

---

### Phase 2: Create Test Users

After infrastructure deployment, create test users with different tenant IDs:

```bash
# Get User Pool ID from outputs
USER_POOL_ID=$(terraform output -raw cognito_user_pool_id)

# Create Tenant A user
aws cognito-idp admin-create-user \
  --user-pool-id $USER_POOL_ID \
  --username tenantA@example.com \
  --user-attributes \
      Name=email,Value=tenantA@example.com \
      Name=custom:tenant_id,Value=company_A \
      Name=custom:role,Value=admin \
  --temporary-password TempPassword123!

# Create Tenant B user
aws cognito-idp admin-create-user \
  --user-pool-id $USER_POOL_ID \
  --username tenantB@example.com \
  --user-attributes \
      Name=email,Value=tenantB@example.com \
      Name=custom:tenant_id,Value=company_B \
      Name=custom:role,Value=admin \
  --temporary-password TempPassword123!
```

---

### Phase 3: Frontend Configuration

#### 1. Configure Environment Variables

```bash
cd ../frontend
cp .env.example .env.local
```

Edit `.env.local` with values from Terraform outputs:

```env
VITE_AWS_REGION=us-east-1
VITE_COGNITO_USER_POOL_ID=<from terraform output>
VITE_COGNITO_CLIENT_ID=<from terraform output>
VITE_COGNITO_DOMAIN=<your-domain-prefix>
VITE_API_ENDPOINT=<from terraform output>
VITE_REDIRECT_SIGN_IN=http://localhost:5173/callback
VITE_REDIRECT_SIGN_OUT=http://localhost:5173
```

#### 2. Install Frontend Dependencies

```bash
npm install
```

#### 3. Test Locally

```bash
npm run dev
```

Open http://localhost:5173 and test:
- Login with `tenantA@example.com`
- Create some tasks
- Logout and login with `tenantB@example.com`
- Verify you cannot see Tenant A's tasks ✅

---

### Phase 4: Production Deployment

#### 1. Update Environment for Production

Update `.env.local`:

```env
VITE_REDIRECT_SIGN_IN=https://<cloudfront-domain>/callback
VITE_REDIRECT_SIGN_OUT=https://<cloudfront-domain>
```

#### 2. Build Frontend

```bash
npm run build
```

#### 3. Deploy to S3

```bash
# Get bucket name from Terraform outputs
S3_BUCKET=$(cd ../terraform && terraform output -raw s3_bucket_name)

# Sync build to S3
aws s3 sync dist/ s3://$S3_BUCKET/
```

#### 4. Invalidate CloudFront Cache

```bash
# Get distribution ID
DISTRIBUTION_ID=$(cd ../terraform && terraform output -raw cloudfront_distribution_id)

# Create invalidation
aws cloudfront create-invalidation \
  --distribution-id $DISTRIBUTION_ID \
  --paths "/*"
```

#### 5. Update Cognito Callback URLs

Go to AWS Console → Cognito → User Pools → Your Pool → App integration → App clients

Add production URLs:
- Callback URL: `https://<cloudfront-domain>/callback`
- Sign-out URL: `https://<cloudfront-domain>`

---

## 🧪 Testing Multi-Tenant Isolation

### Test Scenario 1: Tenant Isolation

1. Login as `tenantA@example.com`
2. Create 3-5 tasks
3. Note the task IDs
4. Logout
5. Login as `tenantB@example.com`
6. ✅ Verify: You should see **zero** tasks
7. Create 2-3 tasks for Tenant B
8. ✅ Verify: Tasks have different tenant_id prefix

### Test Scenario 2: Direct API Testing

```bash
# Get API URL
API_URL=$(cd terraform && terraform output -raw api_gateway_url)

# Login and get JWT token (use browser dev tools)
# Then test API directly

curl -X GET "$API_URL/tasks" \
  -H "Authorization: Bearer <YOUR_JWT_TOKEN>"
```

### Test Scenario 3: Cross-Tenant Attack Prevention

Try to update/delete a task from Tenant A using Tenant B's JWT:

```bash
curl -X DELETE "$API_URL/tasks/<tenant_A_task_id>" \
  -H "Authorization: Bearer <TENANT_B_JWT>"
```

✅ Expected Result: 404 Not Found (task doesn't exist for this tenant)

---

## 📊 Monitoring

### CloudWatch Logs

```bash
# View Lambda logs
aws logs tail /aws/lambda/multi-tenant-saas-dev-createTask --follow
aws logs tail /aws/lambda/multi-tenant-saas-dev-getTasks --follow
```

### DynamoDB Table

```bash
# View items (replace with your table name)
aws dynamodb scan --table-name multi-tenant-saas-dev-tasks --limit 10
```

---

## 🔐 Security Verification

### ✅ Checklist

- [ ] JWT token contains `custom:tenant_id` claim
- [ ] DynamoDB queries use `tenant_id` as partition key
- [ ] Lambda functions never accept `tenant_id` from request body
- [ ] Conditional updates/deletes prevent cross-tenant access
- [ ] All API endpoints require Cognito authorization
- [ ] CloudFront enforces HTTPS
- [ ] S3 bucket has no public access

---

## 🧹 Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

**Warning**: This will delete:
- All DynamoDB data
- S3 bucket contents
- CloudFront distribution
- Cognito User Pool (all users)
- Lambda functions
- API Gateway

---

## 🐛 Troubleshooting

### Error: "Cognito domain already exists"

The `cognito_domain_prefix` must be globally unique. Update it in `terraform.tfvars`.

### Error: "Authorization header requires 'Bearer' scheme"

Ensure the Authorization header is formatted as:
```
Authorization: Bearer <token>
```

### Frontend not loading after deployment

1. Check CloudFront invalidation status
2. Clear browser cache
3. Verify S3 bucket has files
4. Check CloudFront distribution status (must be "Deployed")

### Tasks not loading

1. Check browser console for errors
2. Verify API Gateway URL in `.env.local`
3. Check JWT token is being sent (Network tab)
4. View Lambda CloudWatch logs for errors

---

## 📚 Architecture Review

### Data Flow

```
User → CloudFront → S3 (React App)
       ↓
User logs in → Cognito Hosted UI → JWT with tenant_id
       ↓
React App calls API → API Gateway (validates JWT)
       ↓
Lambda extracts tenant_id from JWT
       ↓
DynamoDB query with tenant_id as PK → Tenant-isolated data
```

### Security Layers

1. **Network**: HTTPS everywhere
2. **Authentication**: Cognito JWT
3. **Authorization**: API Gateway Cognito Authorizer
4. **Data**: DynamoDB partition key isolation
5. **Application**: Lambda enforces tenant_id from JWT only

---

## 🎯 What This Demonstrates

✅ Multi-tenant SaaS architecture
✅ Serverless scalability
✅ Identity-driven data isolation
✅ Infrastructure as Code (Terraform)
✅ Modern frontend with React
✅ JWT-based authentication
✅ Zero-trust security model
✅ Production-ready patterns

---

## 📞 Next Steps

1. Add pagination for task lists
2. Implement real-time updates with WebSocket
3. Add CloudWatch dashboards
4. Set up CI/CD pipeline
5. Add API rate limiting
6. Implement audit logging
7. Add custom domain with ACM certificate
8. Implement backup strategy for DynamoDB

---

**Built with ❤️ as a demonstration of production SaaS architecture**
