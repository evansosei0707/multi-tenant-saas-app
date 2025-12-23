# 🚀 DNS Setup Guide for Namecheap

## Overview

Your custom domain `my-projects-aws.site` needs DNS records to:
1. Validate ACM certificates
2. Point to CloudFront and API Gateway

---

## Step 1: ACM Certificate Validation

After running `terraform apply`, get the DNS validation records:

```bash
terraform output acm_cloudfront_validation_records
terraform output acm_api_validation_records
```

### Add to Namecheap DNS

1. Log in to **Namecheap**
2. Go to **Domain List** → **Manage** for `my-projects-aws.site`
3. Click **Advanced DNS**
4. Add the validation records (usually CNAME type)

**Example:**
- **Type**: CNAME
- **Host**: `_abc123def456...`
- **Value**: `_xyz789...acm-validations.aws.`
- **TTL**: Automatic

> ⚠️ **Important**: You'll get 2 sets of records - one for CloudFront (apex domain) and one for API Gateway (api subdomain)

---

## Step 2: Wait for Certificate Validation

After adding records, ACM will automatically validate (usually takes 5-30 minutes).

Check status:
```bash
terraform refresh
terraform output
```

---

## Step 3: Point Domain to AWS Services

Once certificates are validated, add CNAME records:

###  CloudFront (Root Domain)

**Option A (Recommended): ALIAS Record**  
Namecheap supports ALIAS records for root domain:
- **Type**: ALIAS
- **Host**: `@`
- **Value**: Get from `terraform output cloudfront_domain_name`
- **TTL**: Automatic

**Option B: CNAME Flattening**  
If ALIAS not available:
- **Type**: CNAME
- **Host**: `@`
- **Value**: Your CloudFront domain
- **TTL**: Automatic

### API Gateway (Subdomain)

- **Type**: CNAME
- **Host**: `api`
- **Value**: Get from `terraform output api_custom_domain_target`
- **TTL**: Automatic

---

## Example DNS Configuration

After setup, your Namecheap Advanced DNS should look like:

| Type | Host | Value | TTL |
|------|------|-------|-----|
| CNAME | _abc123... | _xyz...acm-validations.aws. | Automatic |
| CNAME | _def456... | _pqr...acm-validations.aws. | Automatic |
| ALIAS | @ | d123abc.cloudfront.net | Automatic |
| CNAME | api | abc123.execute-api.us-east-1.amazonaws.com | Automatic |

---

## Verification

### Test DNS Propagation

```bash
# Check root domain
dig my-projects-aws.site

# Check API subdomain
dig api.my-projects-aws.site
```

### Test HTTPS

```bash
# CloudFront
curl -I https://my-projects-aws.site

# API Gateway
curl -I https://api.my-projects-aws.site
```

---

## Troubleshooting

### Certificate Stuck in "Pending Validation"

- Double-check DNS records are exactly as provided
- Wait 30-60 minutes
- DNS propagation can take time
- Ensure no typos in CNAME values

### "DNS_NAME_NOT_FOUND" Error

- CNAME records take 5-15 minutes to propagate
- Use `dig` or `nslookup` to verify
- Clear your DNS cache: `ipconfig /flushdns` (Windows)

### CloudFront "Distribution must have alternate domain names" Error

- This shouldn't happen if you set `custom_domain` in terraform.tfvars
- Verify the ACM certificate is validated before CloudFront uses it

---

## Timeline

- **ACM Validation**: 5-30 minutes after adding DNS records
- **DNS Propagation**: 5 minutes to 48 hours (typically 15-30 minutes)
- **HTTPS Ready**: Immediately after DNS propagation

---

##  Summary Commands

```bash
# 1. Deploy infrastructure
terraform apply

# 2. Get validation records
terraform output acm_cloudfront_validation_records
terraform output acm_api_validation_records

# 3. Add to Namecheap, then wait...

# 4. Get CNAME targets
terraform output cloudfront_domain_name
terraform output api_custom_domain_target

# 5. Add CNAME records to Namecheap

# 6. Test
curl -I https://my-projects-aws.site
curl -I https://api.my-projects-aws.site
```

---

**Note**: Keep Terraform outputs handy! You'll need them for DNS configuration.
