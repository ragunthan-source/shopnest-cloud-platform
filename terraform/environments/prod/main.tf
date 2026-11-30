terraform {
  required_version = ">= 1.10.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "ShopNest"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "shopnest-cloud-platform"
      Compliance  = "High-Availability"
    }
  }
}

# 1. Security Module (KMS Keys & Secrets)
module "security" {
  source      = "../../modules/security"
  environment = var.environment
}

# 2. Networking Module (Multi-AZ VPC, 3x NAT Gateways)
module "networking" {
  source                    = "../../modules/networking"
  environment               = var.environment
  vpc_cidr                  = "10.100.0.0/16"
  availability_zones        = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]
  public_subnet_cidrs       = ["10.100.1.0/24", "10.100.2.0/24", "10.100.3.0/24"]
  private_app_subnet_cidrs  = ["10.100.11.0/24", "10.100.12.0/24", "10.100.13.0/24"]
  private_db_subnet_cidrs   = ["10.100.21.0/24", "10.100.22.0/24", "10.100.23.0/24"]
  enable_single_nat_gateway = false # High availability across all 3 AZs for production
  cluster_name              = var.cluster_name
}

# 3. EKS Module (Production EKS Cluster with M5 nodes)
module "eks" {
  source              = "../../modules/eks"
  environment         = var.environment
  cluster_name        = var.cluster_name
  kubernetes_version  = "1.31"
  vpc_id              = module.networking.vpc_id
  private_subnet_ids  = module.networking.private_app_subnet_ids
  kms_key_arn         = module.security.eks_kms_key_arn
  node_instance_types = ["m5.large"]
  desired_size        = 3
  min_size            = 2
  max_size            = 6
  capacity_type       = "ON_DEMAND"
  node_disk_size_gb   = 50
}

# 4. ECR Module (Immutable Registries)
module "ecr" {
  source               = "../../modules/ecr"
  environment          = var.environment
  image_tag_mutability = "IMMUTABLE" # Production security: prevent tag overwriting
  max_image_count      = 50
}

# 5. RDS Module (High-Availability Multi-AZ PostgreSQL)
module "rds" {
  source                  = "../../modules/rds"
  environment             = var.environment
  vpc_id                  = module.networking.vpc_id
  private_db_subnet_ids   = module.networking.private_db_subnet_ids
  rds_security_group_id   = module.networking.rds_security_group_id
  kms_key_arn             = module.security.rds_kms_key_arn
  instance_class          = "db.t4g.small"
  allocated_storage       = 50
  max_allocated_storage   = 300
  multi_az                = true # Synchronous secondary standby instance in separate AZ
  backup_retention_period = 30   # 30-day point-in-time recovery window
  deletion_protection     = true # Prevent catastrophic accidental deletion
  database_name           = "shopnest_db"
  admin_username          = "shopnest_admin"
}

# 6. IAM Module (OIDC & IRSA)
module "iam" {
  source                = "../../modules/iam"
  environment           = var.environment
  github_repo           = var.github_repo
  eks_oidc_provider_arn = module.eks.oidc_provider_arn
  eks_oidc_provider_url = module.eks.oidc_provider_url
}

# 7. Storage Module (Production Media Bucket)
module "storage" {
  source        = "../../modules/storage"
  environment   = var.environment
  bucket_prefix = "shopnest-assets-prod"
}

# 8. Monitoring Module (Production Alarms & Logs)
module "monitoring" {
  source           = "../../modules/monitoring"
  environment      = var.environment
  rds_instance_id  = module.rds.instance_id
  eks_cluster_name = module.eks.cluster_id
}
