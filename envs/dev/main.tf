terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # NOTE:
  # For remote state, create a backend.hcl file and run:
  # terraform init -reconfigure -backend-config=backend.hcl
  #
  # This repo includes a bootstrap module (module.state_backend) to create S3 + DynamoDB.
  # Run once:
  # terraform apply -target=module.state_backend
}

provider "aws" {
  region = var.aws_region
}

locals {
  name = "learn-${var.env}"                 
  common_tags = merge(var.tags, {
    Environment = var.env
    Project     = "terraform-aws-3env-learning"
  })
}

module "state_backend" {
  source              = "../../modules/state_backend"
  count               = var.enable_state_backend ? 1 : 0
  name                = local.name
  bucket_name         = var.state_bucket_name
  dynamodb_table_name = var.state_lock_table_name
  tags                = local.common_tags
}

module "network" {
  source               = "../../modules/network"
  name                 = local.name
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = true
  tags                 = local.common_tags
}

module "security" {
  source                = "../../modules/security"
  name                  = local.name
  vpc_id                = module.network.vpc_id
  app_port              = 80
  allowed_ingress_cidrs = ["0.0.0.0/0"]
  enable_https          = var.enable_https
  tags                  = local.common_tags
}

# ACM certificate (optional)
module "acm" {
  source        = "../../modules/acm"
  count         = var.enable_https ? 1 : 0
  name          = local.name
  domain_name   = var.domain_name
  hosted_zone_id = var.hosted_zone_id
  tags          = local.common_tags
}

module "alb" {
  source            = "../../modules/alb"
  name              = local.name
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  target_port       = 80
  health_check_path = "/"
  tags              = local.common_tags
}


# Route53 alias record to ALB (optional)
module "dns" {
  source         = "../../modules/dns"
  count          = var.enable_https ? 1 : 0
  hosted_zone_id = var.hosted_zone_id
  record_name    = var.domain_name
  alb_dns_name   = module.alb.alb_dns_name
  alb_zone_id    = module.alb.alb_zone_id
  tags           = local.common_tags
}

module "compute" {
  source             = "../../modules/compute"
  name               = local.name
  private_subnet_ids = module.network.private_subnet_ids
  app_sg_id          = module.security.app_sg_id
  target_group_arn   = module.alb.target_group_arn

  instance_type     = var.instance_type
  desired_capacity  = var.desired_capacity
  min_size          = var.min_size
  max_size          = var.max_size

  tags = local.common_tags
}
