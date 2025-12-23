# Multi-Tenant SaaS Application - Project Summary

## 📌 Project Overview

A **production-ready, fully serverless multi-tenant SaaS Task Management application** built on AWS infrastructure using Terraform. This project demonstrates enterprise-level architecture patterns with strict data isolation, serverless scalability, and modern security practices.

---

## 🏗️ Architecture Summary

### Infrastructure Components

| Component | Technology | Purpose |
|-----------|------------|---------|
| **Authentication** | Amazon Cognito | User authentication with custom tenant attributes |
| **API Layer** | API Gateway REST API | Secure API entry with Cognito authorization |
| **Business Logic** | AWS Lambda (Node.js 20.x) | 4 CRUD functions with tenant isolation |
| **Data Storage** | Amazon DynamoDB | Tenant-partitioned NoSQL database |
| **Frontend Hosting** | Amazon S3 + CloudFront | Static website hosting with global CDN |
| **Infrastructure** | Terraform | Complete IaC for repeatable deployments |
| **Logging** | CloudWatch Logs | Centralized logging and monitoring |

### Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Security Layers                           │
├─────────────────────────────────────────────────────────────┤
│ 1. Network: HTTPS Everywhere (CloudFront + API Gateway)    │
│ 2. Authentication: Cognito JWT with custom claims          │
│ 3. Authorization: API Gateway Cognito Authorizer           │
│ 4. Data Layer: DynamoDB Partition Key (tenant_id)          │
│ 5. Application: Lambda JWT validation + Conditional ops    │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔑 Key Features

### ✅ Multi-Tenancy
- **Tenant Identification**: Custom Cognito attribute `custom:tenant_id`
- **Data Isolation**: DynamoDB partition key = `tenant_id`
- **Query Enforcement**: All Lambda functions filter by tenant
- **Cross-Tenant Protection**: Conditional updates/deletes

### ✅ Serverless Architecture
- **Auto-Scaling**: All services scale automatically
- **Pay-Per-Use**: No infrastructure maintenance costs
- **High Availability**: AWS-managed services (99.99% SLA)
- **Global Distribution**: CloudFront CDN with edge caching

### ✅ Security Best Practices
- **JWT-Based Auth**: Cognito-issued tokens with claims
- **Least Privilege IAM**: Lambda has minimal DynamoDB permissions
- **No Public Access**: S3 bucket locked down to CloudFront OAI
- **Encryption**: DynamoDB encryption at rest enabled
- **HTTPS Only**: All traffic encrypted in transit

### ✅ Modern Frontend
- **React 18**: Modern component-based UI
- **Vite Build Tool**: Fast development and optimized builds
- **Dark Theme**: Professional glassmorphism design
- **Responsive**: Mobile-first design approach
- **OAuth Flow**: Standard code exchange pattern

---

## 📁 Project Structure

```
multi-tenant-saas-app/
├── terraform/                      # Infrastructure as Code
│   ├── main.tf                     # Root configuration
│   ├── variables.tf                # Input variables
│   ├── outputs.tf                  # Output values
│   ├── terraform.tfvars.example    # Configuration template
│   └── modules/
│       ├── cognito/                # Authentication service
│       ├── dynamodb/               # Database configuration
│       ├── lambda/                 # Function resources
│       ├── api_gateway/            # API configuration
│       ├── s3_frontend/            # S3 bucket setup
│       └── cloudfront/             # CDN distribution
│
├── backend/
│   └── lambdas/
│       ├── createTask/             # POST /tasks
│       ├── getTasks/               # GET /tasks
│       ├── updateTask/             # PUT /tasks/{taskId}
│       └── deleteTask/             # DELETE /tasks/{taskId}
│
├── frontend/                       # React application
│   ├── src/
│   │   ├── config.js               # AWS configuration
│   │   ├── services/
│   │   │   ├── api.js              # API client with JWT
│   │   │   └── auth.js             # Auth utilities
│   │   ├── pages/
│   │   │   ├── Login.jsx           # Landing page
│   │   │   ├── Callback.jsx        # OAuth handler
│   │   │   └── Dashboard.jsx       # Task management UI
│   │   └── styles/                 # CSS modules
│   ├── package.json
│   └── vite.config.js
│
├── DEPLOYMENT.md                   # Deployment guide
├── ReadMe.md                       # Original requirements
└── .gitignore                      # Git exclusions
```

---

## 🔐 Multi-Tenant Isolation Strategy

### Design Philosophy
**"Tenant isolation by architecture, not by convention"**

### Implementation

#### 1. Identity Layer (Cognito)
```
JWT Claim Structure:
{
  "sub": "user-uuid",
  "email": "user@example.com",
  "custom:tenant_id": "company_A",    ← Tenant identifier
  "custom:role": "admin",             ← Role-based access
  "exp": 1234567890
}
```

#### 2. Data Layer (DynamoDB)
```
Table Design:
- Partition Key: tenant_id (e.g., "tenant#company_A")
- Sort Key: task_id (e.g., "task#uuid")

Physical Isolation:
- Queries MUST provide partition key
- Cross-partition reads impossible
- Tenant data physically separated
```

#### 3. Application Layer (Lambda)
```javascript
// BAD: Accepting tenant_id from request
const tenantId = JSON.parse(event.body).tenant_id; // ❌ Security risk!

// GOOD: Extract from verified JWT
const tenantId = event.requestContext
  .authorizer
  .claims['custom:tenant_id']; // ✅ Trusted source
```

#### 4. Conditional Operations
```javascript
// Update with ownership verification
await dynamodb.update({
  Key: {
    tenant_id: `tenant#${tenantId}`,
    task_id: taskId
  },
  ConditionExpression: 'tenant_id = :tenantId',  // ✅ Hard block
  // ... update logic
});
```

---

## 🎯 What This Project Demonstrates

### Technical Skills
- ✅ AWS Serverless Architecture (Lambda, API Gateway, DynamoDB)
- ✅ Infrastructure as Code with Terraform
- ✅ Multi-tenant system design
- ✅ Security-first development
- ✅ React frontend development
- ✅ OAuth 2.0 / OpenID Connect
- ✅ RESTful API design
- ✅ NoSQL database modeling

### Architecture Patterns
- ✅ Event-driven design
- ✅ Stateless microservices
- ✅ Identity-driven authorization
- ✅ Partition-based data isolation
- ✅ API Gateway integration patterns
- ✅ CloudFront edge caching

### DevOps Practices
- ✅ Modular infrastructure code
- ✅ Environment-based configuration
- ✅ Automated deployments
- ✅ Comprehensive logging
- ✅ Cost-optimized design

---

## 📊 Cost Optimization

### Pricing Model (AWS Free Tier)

| Service | Free Tier | Beyond Free Tier |
|---------|-----------|------------------|
| Cognito | 50,000 MAU/month | $0.0055 per MAU |
| Lambda | 1M requests/month | $0.20 per 1M requests |
| API Gateway | 1M requests/month (12 months) | $3.50 per million |
| DynamoDB | 25 GB storage, 25 WCU, 25 RCU | On-demand pricing |
| CloudFront | 1 TB data transfer/month (12 months) | $0.085 per GB |
| S3 | 5 GB storage | $0.023 per GB |

**Estimated Monthly Cost (Low Traffic)**: $0 - $5

---

## 🔄 Request Flow

### User Journey
```
1. User → CloudFront URL
2. CloudFront → S3 (React App)
3. User clicks "Sign In"
4. React → Cognito Hosted UI
5. User authenticates
6. Cognito → Callback URL (with code)
7. React exchanges code for JWT
8. React stores JWT in localStorage
9. User creates task
10. React → API Gateway (with Authorization: Bearer token)
11. API Gateway validates JWT with Cognito
12. API Gateway → Lambda (with JWT claims)
13. Lambda extracts tenant_id from JWT
14. Lambda → DynamoDB query (PK = tenant_id)
15. DynamoDB → Task data
16. Lambda → API Gateway → React → User
```

---

## 🧪 Testing Scenarios

### Scenario 1: Tenant Isolation
**Goal**: Verify Tenant A cannot access Tenant B data

1. Create Tenant A user with `tenant_id = company_A`
2. Create 5 tasks for Tenant A
3. Create Tenant B user with `tenant_id = company_B`
4. Create 3 tasks for Tenant B
5. ✅ **Verify**: Tenant A sees 5 tasks, Tenant B sees 3 tasks
6. ✅ **Verify**: No overlap in data

### Scenario 2: Cross-Tenant Attack
**Goal**: Prevent unauthorized access

1. Get Tenant A's task ID
2. Use Tenant B's JWT to DELETE Tenant A's task
3. ✅ **Expected Result**: 404 Not Found / Conditional Check Failed
4. ✅ **Verify**: Tenant A's task still exists

### Scenario 3: JWT Expiration
**Goal**: Handle token expiry gracefully

1. Login and get JWT
2. Wait for token expiration (60 minutes)
3. Attempt API call
4. ✅ **Expected Result**: 401 Unauthorized
5. ✅ **Frontend**: Redirect to login

---

## 🚀 Deployment Time

- **Infrastructure**: ~5-10 minutes (Terraform apply)
- **Frontend Build**: ~30 seconds
- **Total**: < 15 minutes

---

## 💡 Future Enhancements

### Short Term
- [ ] Add pagination for task lists
- [ ] Implement task search/filter
- [ ] Add task categories/tags
- [ ] User profile page
- [ ] Email notifications (SES)

### Medium Term
- [ ] WebSocket support for real-time updates (API Gateway v2)
- [ ] Multi-region deployment
- [ ] Advanced IAM roles (read-only, admin, etc.)
- [ ] API rate limiting per tenant
- [ ] Custom domain with ACM certificate

### Long Term
- [ ] Subscription management (Stripe integration)
- [ ] Usage metering per tenant
- [ ] Audit logging to S3
- [ ] Automated backups with point-in-time recovery
- [ ] Multi-factor authentication (MFA)
- [ ] SSO integration (SAML, OAuth providers)

---

##  🏆 Production Readiness Checklist

### ✅ Completed
- [x] Infrastructure as Code
- [x] Multi-tenant data isolation
- [x] JWT-based authentication
- [x] HTTPS everywhere
- [x] Encryption at rest
- [x] Least-privilege IAM
- [x] CloudWatch logging
- [x] Error handling
- [x] Input validation
- [x] Responsive UI

### ⚠️ For Production
- [ ] Custom domain + SSL certificate
- [ ] WAF rules for API Gateway
- [ ] DDoS protection (Shield)
- [ ] Automated backups
- [ ] Disaster recovery plan
- [ ] Load testing
- [ ] Security audit
- [ ] Compliance review (GDPR, SOC 2, etc.)
- [ ] CI/CD pipeline
- [ ] Monitoring dashboards

---

## 📈 Scalability

### Current Limits
- **Cognito**: 50,000 users per pool
- **Lambda**: 1,000 concurrent executions (soft limit)
- **API Gateway**: 10,000 requests/second
- **DynamoDB**: Unlimited storage, throughput
- **CloudFront**: Unlimited bandwidth

### Scaling Strategy
1. **Vertical**: Increase Lambda memory for better CPU
2. **Horizontal**: Auto-scaling by default (serverless)
3. **Database**: On-demand capacity handles spikes
4. **CDN**: CloudFront edges scale globally

---

## 📞 Support & Maintenance

### Monitoring
- CloudWatch Alarms for Lambda errors
- API Gateway metrics (4xx, 5xx errors)
- DynamoDB throttling alerts
- CloudFront cache hit ratio

### Logging
- **Lambda**: Structured JSON logs
- **API Gateway**: Access logs to CloudWatch
- **CloudFront**: Standard logs to S3

### Updates
- **Terraform**: Version-controlled infrastructure
- **Lambda**: Blue/green deployments via aliases
- **Frontend**: Atomic S3 uploads + CloudFront invalidation

---

## 🎓 Learning Outcomes

After building this project, you will understand:

1. **Multi-tenancy**: How to architect SaaS applications
2. **Serverless**: Benefits and tradeoffs of serverless
3. **Security**: Defense in depth, zero-trust principles
4. **AWS Services**: Practical use of 7+ AWS services
5. **IaC**: Terraform best practices
6. **Frontend**: Modern React patterns
7. **APIs**: RESTful design with JWT auth
8. **NoSQL**: DynamoDB key design for multi-tenancy

---

## 🌟 Highlights

> **"This project mirrors how real SaaS companies build cloud-native platforms"**

- 🏢 **Enterprise-Ready**: Follows AWS Well-Architected Framework
- 🔒 **Security-First**: Multiple layers of defense
- 🚀 **Scalable**: Handles 1 to 1,000,000 users with same architecture
- 💰 **Cost**-Effective: Pay only for what you use
- 🔧 **Maintainable**: Clean code, modular design
- 📚 **Well-Documented**: Comprehensive guides and comments

---

**Built as a portfolio project to demonstrate real-world SaaS engineering skills** ✨
