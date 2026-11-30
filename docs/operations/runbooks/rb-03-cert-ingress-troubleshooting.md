# Runbook 03: ALB Ingress & Certificate Troubleshooting

## 1. Trigger / Alert
HTTP 502 / 504 errors on external endpoints, or browser SSL certificate warnings.

## 2. Investigation Steps

### Step 1: Check AWS Load Balancer Controller Logs
```bash
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller --tail=100
```

### Step 2: Verify Target Group Health in AWS
```bash
# Get Target Group ARN created for the Ingress
TG_ARN=$(aws elbv2 describe-target-groups \
    --names $(aws elbv2 describe-load-balancers --query "LoadBalancers[?contains(DNSName, 'shopnest')].LoadBalancerArn" --output text) \
    --query "TargetGroups[0].TargetGroupArn" --output text 2>/dev/null || true)

# Check target health status
aws elbv2 describe-target-health --target-group-arn "$TG_ARN"
```

### Step 3: Check Ingress Resource Annotations
Verify `kubernetes/ingress/ingress.yaml`:
- `alb.ingress.kubernetes.io/target-type: ip` is configured for EKS VPC CNI pod IP routing.
- `alb.ingress.kubernetes.io/healthcheck-path: /healthz` matches the backend endpoint.
- Certificate ARN in `alb.ingress.kubernetes.io/certificate-arn` is issued and in `ISSUED` status in ACM.
