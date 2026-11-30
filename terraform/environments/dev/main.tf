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
    }
  }
}

# 1. Security Module (KMS & Secrets)
module "security" {
  source      = "../../modules/security"
  environment = var.environment
}

# 2. Networking Module (VPC, Subnets, NAT GW, SGs)
module "networking" {
  source                    = "../../modules/networking"
  environment               = var.environment
  vpc_cidr                  = "10.0.0.0/16"
  availability_zones        = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]
  public_subnet_cidrs       = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_app_subnet_cidrs  = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
  private_db_subnet_cidrs   = ["10.0.21.0/24", "10.0.22.0/24", "10.0.23.0/24"]
  enable_single_nat_gateway = true # Cost-optimized for dev
  cluster_name              = var.cluster_name
}

# 3. EKS Module (Cluster & Worker Nodes)
module "eks" {
  source              = "../../modules/eks"
  environment         = var.environment
  cluster_name        = var.cluster_name
  kubernetes_version  = "1.31"
  vpc_id              = module.networking.vpc_id
  private_subnet_ids  = module.networking.private_app_subnet_ids
  kms_key_arn         = module.security.eks_kms_key_arn
  node_instance_types = ["t3.medium"]
  desired_size        = 2
  min_size            = 1
  max_size            = 3
  capacity_type       = "ON_DEMAND"
}

# 4. ECR Module (Container Registries)
module "ecr" {
  source               = "../../modules/ecr"
  environment          = var.environment
  image_tag_mutability = "MUTABLE"
  max_image_count      = 15
}

# 5. RDS Module (PostgreSQL Database)
module "rds" {
  source                  = "../../modules/rds"
  environment             = var.environment
  vpc_id                  = module.networking.vpc_id
  private_db_subnet_ids   = module.networking.private_db_subnet_ids
  rds_security_group_id   = module.networking.rds_security_group_id
  kms_key_arn             = module.security.rds_kms_key_arn
  instance_class          = "db.t4g.micro"
  allocated_storage       = 20
  multi_az                = false # Cost-optimized for dev
  backup_retention_period = 7
  deletion_protection     = false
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

# 7. Storage Module (Application S3 Media Bucket)
module "storage" {
  source        = "../../modules/storage"
  environment   = var.environment
  bucket_prefix = "shopnest-assets-dev"
}

# 8. Monitoring Module (CloudWatch Alarms & Logs)
module "monitoring" {
  source           = "../../modules/monitoring"
  environment      = var.environment
  rds_instance_id  = module.rds.instance_id
  eks_cluster_name = module.eks.cluster_id
}
