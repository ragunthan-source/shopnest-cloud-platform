variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS Cluster"
  type        = string
  default     = "shopnest-cluster"
}

variable "kubernetes_version" {
  description = "Desired Kubernetes control plane version"
  type        = string
  default     = "1.31"
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private application subnet IDs where nodes and pods will be placed"
  type        = list(string)
}

variable "kms_key_arn" {
  description = "KMS Key ARN for EKS secret envelope encryption"
  type        = string
}

variable "node_instance_types" {
  description = "Instance types for the EKS managed node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 5
}

variable "capacity_type" {
  description = "Capacity type for worker nodes (ON_DEMAND or SPOT)"
  type        = string
  default     = "ON_DEMAND"
}

variable "node_disk_size_gb" {
  description = "Root disk size in GiB for each worker node"
  type        = number
  default     = 30
}
