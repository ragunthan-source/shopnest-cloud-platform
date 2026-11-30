# Runbook 01: Troubleshooting Pod CrashLoopBackOff

## 1. Trigger / Alert
Prometheus Alert: `PodCrashLooping` or `KubePodCrashLooping`.

## 2. Severity
**High (P2)** if individual pods; **Critical (P1)** if all deployment replicas fail.

## 3. Investigation Steps

### Step 1: Identify the Failing Pod
```bash
kubectl get pods -n shopnest-prod -l app.kubernetes.io/component=backend
```

### Step 2: Inspect Previous Container Exit State & Logs
```bash
# Check reason for termination (OOMKilled, Error, etc.)
kubectl describe pod <pod-name> -n shopnest-prod

# Inspect logs of the container that crashed
kubectl logs <pod-name> -n shopnest-prod --previous
```

### Step 3: Common Causes & Mitigations
- **Cause 1: Database Unreachable**:
  - Log shows: `OperationalError: could not connect to server`.
  - Fix: Verify RDS Security Group permits ingress from EKS Node SG; verify `/readyz` probe.
- **Cause 2: Out Of Memory (OOMKilled)**:
  - `describe pod` shows `OOMKilled: true` (Exit code 137).
  - Fix: Increase memory limit in `kubernetes/overlays/prod/patches/prod-resources.yaml` from 512Mi to 1Gi.
- **Cause 3: Missing Environment Variable / Secret**:
  - Log shows: `KeyError` or Pydantic ValidationError.
  - Fix: Verify `shopnest-secrets` exists in namespace and has all required keys.

## 4. Rollback Consideration
If crashloop is caused by a faulty code commit:
```bash
kubectl rollout undo deployment/prod-shopnest-backend -n shopnest-prod
```
