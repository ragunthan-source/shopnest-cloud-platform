# ShopNest – AWS Infrastructure Deployment Guide

> **NOTICE**: This guide contains instructions for deploying to your own personal AWS account. Do not execute these provisioning commands unless you are intentionally implementing this platform.

---

## 1. Prerequisites
- An active AWS Account with Administrator access.
- AWS CLI configured (`aws configure`).
- Terraform v1.10.0+ installed.
- `kubectl` and `kustomize` installed.

---

## 2. Step 1: Remote State Bootstrap
Before provisioning environments, create the remote S3 state bucket and KMS encryption key:

```bash
cd terraform/bootstrap
terraform init
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```
*Note the output `state_bucket_id`.*

---

## 3. Step 2: Configure Environment Backends
Rename the example backend configuration files:
```bash
# For Dev:
cp terraform/environments/dev/backend.tf.example terraform/environments/dev/backend.tf
# Update 'bucket' in backend.tf with your state_bucket_id

# For Prod:
cp terraform/environments/prod/backend.tf.example terraform/environments/prod/backend.tf
# Update 'bucket' in backend.tf with your state_bucket_id
```

---

## 4. Step 3: Provision Dev Environment
```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Update github_repo and aws_region if needed

terraform init
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
```
*Wait approximately 15-20 minutes for EKS and RDS to finish provisioning.*

---

## 5. Step 4: Configure Kubectl & Deploy Workloads
Connect to the new EKS cluster:
```bash
aws eks update-kubeconfig --region us-east-1 --name shopnest-dev-cluster

# Verify cluster nodes
kubectl get nodes

# Deploy development workloads with Kustomize
kubectl apply -k kubernetes/overlays/dev

# Check rollout status
kubectl rollout status deployment/dev-shopnest-backend -n shopnest-dev
kubectl rollout status deployment/dev-shopnest-frontend -n shopnest-dev
```

---

## 6. Step 5: Teardown & Resource Cleanup
To prevent ongoing cloud charges when you are done testing:
```bash
# 1. Delete Kubernetes workloads
kubectl delete -k kubernetes/overlays/dev

# 2. Destroy Dev Infrastructure
cd terraform/environments/dev
terraform destroy -auto-approve

# 3. Destroy Bootstrap State Bucket (if no longer needed)
cd terraform/bootstrap
terraform destroy -auto-approve
```
