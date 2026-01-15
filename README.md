# Terraform AWS 3-Environment Learning Infrastructure (dev/qa/prod)

This repo provisions a complete AWS baseline for learning (and a realistic structure):

- VPC (DNS on) in **2 AZs**
- **Public subnets** (ALB) + **Private subnets** (App)
- Internet Gateway, NAT Gateway, route tables
- Security Groups: ALB SG + App SG
- Application Load Balancer (ALB), Target Group, Listener (HTTP 80)
- Launch Template + Auto Scaling Group (EC2) in private subnets
- **Remote state** (S3) + **state locking** (DynamoDB) — optional but recommended

> NOTE: This is a learning project. For real production, you'd typically add TLS (ACM + HTTPS), Route53, WAF, centralized logging, alarms, etc.

---

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured (`aws configure`)
- Permissions for VPC/EC2/ELBv2/IAM/S3/DynamoDB (if using remote state)

---

## Quick start (local state)

### Dev
```bash
cd envs/dev
terraform init
terraform plan
terraform apply
```

Open the output **alb_url** in browser.

Repeat for:
- `envs/qa`
- `envs/prod`

---

## Remote state (S3 backend + Dynamo lock)

Terraform backends cannot use variables directly, so this repo uses:
- a **one-time bootstrap** to create the S3 bucket + DynamoDB table
- then you configure backend with a small `backend.hcl` file per env

### 1) Bootstrap remote state resources
Pick ONE environment to bootstrap from (dev recommended):

```bash
cd envs/dev
terraform init
terraform apply -target=module.state_backend
```

This creates:
- S3 bucket (versioning + encryption)
- DynamoDB table (LockID)

### 2) Create `backend.hcl` (per env)
Example for dev (create a file `envs/dev/backend.hcl`):
```hcl
bucket         = "YOUR_BUCKET_NAME"
key            = "dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "YOUR_LOCK_TABLE"
encrypt        = true
```

### 3) Re-init with backend config
```bash
cd envs/dev
terraform init -reconfigure -backend-config=backend.hcl
terraform apply
```

Do the same for qa/prod (change the `key` to `qa/...` and `prod/...`).

---

## Destroy

```bash
cd envs/dev
terraform destroy
```

Repeat per environment.

If you used remote state, **do NOT delete the state bucket/table** until you're done with all environments.


---

## HTTPS (ACM) + Route53 (optional, more production-like)

This repo can optionally provision:
- ACM certificate (DNS validated)
- ALB HTTPS listener on 443
- HTTP (80) redirect to HTTPS
- Route53 A-record (alias) pointing your domain to the ALB

### Requirements
- You must own a domain and have a **public Route53 hosted zone** in the same AWS account.
- Provide:
  - `enable_https = true`
  - `domain_name` (e.g., "app-dev.example.com")
  - `hosted_zone_id` (Route53 Hosted Zone ID)

### How it works
- Terraform creates an ACM cert for `domain_name`
- Creates DNS validation records in Route53
- Waits for validation
- Creates ALB HTTPS listener
- Creates Route53 alias A record for the ALB

### Example (dev)
Edit `envs/dev/terraform.tfvars`:
```hcl
enable_https   = true
domain_name    = "app-dev.example.com"
hosted_zone_id = "Z123456ABCDEFG"
```

Then:
```bash
cd envs/dev
terraform init
terraform apply
```

After apply, open:
- `https://app-dev.example.com`
