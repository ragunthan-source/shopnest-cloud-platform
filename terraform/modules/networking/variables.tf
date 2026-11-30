variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones for multi-AZ subnet distribution"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (Load Balancers & NAT Gateways)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_app_subnet_cidrs" {
  description = "CIDR blocks for private application subnets (EKS Worker Nodes & Pods)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
}

variable "private_db_subnet_cidrs" {
  description = "CIDR blocks for private database subnets (RDS PostgreSQL)"
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24", "10.0.23.0/24"]
}

variable "enable_single_nat_gateway" {
  description = "If true, provision a single shared NAT Gateway (cost-optimized for dev). If false, provision one per AZ (high-availability for prod)."
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "EKS Cluster name for Kubernetes discovery tags"
  type        = string
  default     = "shopnest-cluster"
}

variable "allowed_bastion_cidr_blocks" {
  description = "CIDR blocks permitted to establish SSH connections to Bastion host"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
