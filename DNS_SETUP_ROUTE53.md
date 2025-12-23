# 🚀 DNS Setup Guide for AWS Route 53 (Recommended)

## Overview

This guide shows how to delegate DNS management for `my-projects-aws.site` from Namecheap to AWS Route 53.

**Why Route 53?**
- ✅ Automatic ACM certificate validation
- ✅ ALIAS records for apex domain (better than CNAME)
- ✅ All AWS services in one place
- ✅ Better integration and performance
- ✅ Health checks and failover capabilities

---

## Step-by-Step Setup

### Step 1: Deploy Infrastructure

```bash
cd terraform
terraform init
terraform apply
```

This creates:
- Route 53 Hosted Zone for `my-projects-aws.site`
- ACM certificates (auto-validated via Route 53)
- DNS records for CloudFront and API Gateway
- All AWS infrastructure

---

### Step 2: Get Route 53 Nameservers

After deployment, get the nameservers:

```bash
terraform output route53_name_servers
```

You'll see 4 nameservers like:
```
[
  "ns-123.awsdns-12.com",
  "ns-456.awsdns-56.net",
  "ns-789.awsdns-78.org",
  "ns-012.awsdns-01.co.uk"
]
```

---

### Step 3: Update Namecheap Nameservers

1. **Log in to Namecheap**
   - Go to [Namecheap Dashboard](https://ap.www.namecheap.com/)

2. **Navigate to Domain**
   - Click **Domain List**
   - Find `my-projects-aws.site`
   - Click **Manage**

3. **Change Nameservers**
   - Scroll to **NAMESERVERS** section
   - Select **Custom DNS** from dropdown
   - Add all 4 AWS nameservers (one per field)
   - Click the ✓ (checkmark) to save

**Example:**
```
Nameserver 1: ns-123.awsdns-12.com
Nameserver 2: ns-456.awsdns-56.net
Nameserver 3: ns-789.awsdns-78.org
Nameserver 4: ns-012.awsdns-01.co.uk
```

---

### Step 4: Wait for DNS Propagation

**Timeline:**
- **Namecheap shows**: Changes saved immediately
- **DNS propagation**: 5 minutes to 48 hours (typically 1-4 hours)
- **SSL certificates**: Auto-validate once DNS propagates

**Check propagation:**
```bash
# Check nameservers
dig NS my-projects-aws.site

# Should show AWS nameservers
nslookup -type=NS my-projects-aws.site
```

---

### Step 5: Verify Everything Works

Once propagation is complete:

```bash
# Check CloudFront domain
dig my-projects-aws.site

# Check API subdomain  
dig api.my-projects-aws.site

# Test HTTPS
curl -I https://my-projects-aws.site
curl -I https://api.my-projects-aws.site
```

---

## What Terraform Automatically Creates in Route 53

### 1. Hosted Zone
- Domain: `my-projects-aws.site`
- Type: Public
- Nameservers: 4 AWS nameservers

### 2. ACM Validation Records
- Automatically created for certificate validation
- Type: CNAME
- Validates both CloudFront and API Gateway certificates

### 3. CloudFront Record (Apex Domain)
- Name: `my-projects-aws.site`
- Type: **ALIAS** (better than CNAME!)
- Target: CloudFront distribution
- Health check: No

### 4. API Gateway Record (Subdomain)
- Name: `api.my-projects-aws.site`
- Type: **ALIAS**
- Target: API Gateway regional endpoint
- Health check: Yes

---

## Advantages Over Manual DNS

| Feature | Namecheap Manual | Route 53 Auto |
|---------|-----------------|---------------|
| ACM Validation | Manual CNAME | ✅ Automatic |
| Apex Domain | CNAME Flattening | ✅ Native ALIAS |
| DNS Changes | Manual updates | ✅ Terraform |
| Health Checks | ❌ Not available | ✅ Built-in |
| TTL Control | Limited | ✅ Full control |

---

## Troubleshooting

### Nameservers Not Updating

**Check current nameservers:**
```bash
dig NS my-projects-aws.site +short
```

**If still showing Namecheap:**
- Wait longer (can take up to 48 hours)
- Clear DNS cache: `ipconfig /flushdns` (Windows)
- Try different DNS server: `dig @8.8.8.8 NS my-projects-aws.site`

### Certificate Still Pending

**Check certificate status:**
```bash
aws acm list-certificates --region us-east-1
aws acm describe-certificate --certificate-arn <ARN> --region us-east-1
```

**Common issues:**
- DNS not propagated yet → Wait
- Wrong nameservers → Double-check Namecheap
- Region mismatch → CloudFront cert must be in us-east-1

### Can't Access Website

1. **Check DNS:**
   ```bash
   nslookup my-projects-aws.site
   ```

2. **Check CloudFront:**
   ```bash
   aws cloudfront get-distribution --id <DISTRIBUTION_ID>
   ```

3. **Check Route 53:**
   ```bash
   aws route53 list-resource-record-sets --hosted-zone-id <ZONE_ID>
   ```

---

## Managing DNS After Setup

### Adding New Subdomains

All future subdomains go through Route 53:

```hcl
# In Route 53 module or main Terraform
resource "aws_route53_record" "blog" {
  zone_id = module.route53[0].zone_id
  name    = "blog.my-projects-aws.site"
  type    = "CNAME"
  ttl     = 300
  records = ["mybloghost.com"]
}
```

### Viewing Records

```bash
# AWS Console
# Route 53 → Hosted Zones → my-projects-aws.site

# AWS CLI
aws route53 list-resource-record-sets \
  --hosted-zone-id $(terraform output -raw route53_zone_id)
```

---

## Rollback (If Needed)

To switch back to Namecheap DNS:

1. **In Namecheap:**
   - Nameservers → Select "Namecheap BasicDNS"
   
2. **In Terraform:**
   - Set `custom_domain = ""`  in terraform.tfvars
   - Run `terraform apply`

---

## Summary Checklist

- [ ] Run `terraform apply`
- [ ] Copy 4 Route 53 nameservers from output
- [ ] Update Namecheap to use Custom DNS
- [ ] Paste all 4 nameservers
- [ ] Wait for DNS propagation (check with `dig NS`)
- [ ] Verify ACM certificates are validated
- [ ] Test website: `https://my-projects-aws.site`
- [ ] Test API: `https://api.my-projects-aws.site`

---

**🎉 Done! Your domain is now fully managed by AWS Route 53.**

All future DNS changes can be made via Terraform without touching Namecheap!
