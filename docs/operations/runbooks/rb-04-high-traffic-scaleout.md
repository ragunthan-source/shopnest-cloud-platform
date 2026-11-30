# Runbook 04: High Traffic Surges & HPA Scale-Out

## 1. Trigger / Alert
Prometheus Alert: `HighRequestLatency` or Grafana spike in active requests.

## 2. Investigation Steps

### Step 1: Check Current Horizontal Pod Autoscaler Metrics
```bash
kubectl get hpa -n shopnest-prod
```
Look at:
- `TARGETS`: CPU percentage vs threshold (70%).
- `REPLICAS`: Current number vs max (10).

### Step 2: Check Node Resource Capacity
If pods remain in `Pending` state during scale-up:
```bash
kubectl describe nodes | grep -A 5 "Allocated resources:"
```
If node capacity is exhausted, the EKS Managed Node Group will automatically provision additional EC2 worker nodes up to `max_size: 6`.

### Step 3: Emergency Manual Scale-Out
To instantly scale workloads ahead of anticipated flash sales or marketing events:
```bash
kubectl scale deployment/prod-shopnest-backend --replicas=8 -n shopnest-prod
kubectl scale deployment/prod-shopnest-frontend --replicas=6 -n shopnest-prod
```
