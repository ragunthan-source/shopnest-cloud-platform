# ShopNest – General Operational Troubleshooting Guide

## Quick Diagnostics Flowchart

```text
Problem Detected
  │
  ├── Application 5xx Errors / Pod Crashes -> See RB-01 (Pod CrashLoopBackOff)
  │
  ├── Database Timeouts / Saturation       -> See RB-02 (RDS Failover & Pool Saturation)
  │
  ├── Ingress / SSL Certificate Errors     -> See RB-03 (ALB & Certificate Issues)
  │
  └── Sudden Traffic Spikes / High Latency -> See RB-04 (High Traffic & HPA Scale-Out)
```

## Essential Diagnostic Commands

### 1. Check Pod Health Across Namespaces
```bash
kubectl get pods -A -o wide | grep -v "Running"
```

### 2. View Backend Logs with Timestamps
```bash
kubectl logs -n shopnest-prod -l app.kubernetes.io/component=backend --tail=100 -f
```

### 3. Check Kubernetes Cluster Events
```bash
kubectl get events -n shopnest-prod --sort-by='.metadata.creationTimestamp'
```

### 4. Verify ALB Ingress Targets Health
```bash
kubectl get targetgroupbindings -n shopnest-prod
```
