aws_region = "us-east-1"
env        = "prod"

vpc_cidr = "10.30.0.0/16"
azs      = ["us-east-1a", "us-east-1b"]

public_subnet_cidrs  = ["10.30.1.0/24", "10.30.2.0/24"]
private_subnet_cidrs = ["10.30.11.0/24", "10.30.12.0/24"]

instance_type    = "t3.medium"
desired_capacity = 2
min_size         = 2
max_size         = 4

# Remote state bootstrap module (creates S3+Dynamo once). Keep true for learning.
enable_state_backend = true

# Optionally set explicit names (recommended to avoid name collisions)
# state_bucket_name = "my-unique-tfstate-bucket-name"
# state_lock_table_name = "my-tf-lock-table"

tags = {
  Owner = "bhuvan"
}

# --- HTTPS + Route53 (optional) ---
enable_https   = false
# domain_name    = "app-ENV.example.com"
# hosted_zone_id = "ZXXXXXXXXXXXXXX"
