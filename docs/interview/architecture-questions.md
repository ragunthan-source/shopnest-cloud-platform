# ShopNest – Technical Interview Preparation & Architecture Q&A

This guide contains 20+ realistic technical interview questions and deep-dive answers based directly on the ShopNest cloud architecture.

---

### Q1: Why did you separate public, private application, and private database subnets?
**Answer**:
*"Defense-in-depth and blast radius containment. Public subnets host internet-facing resources like ALBs and NAT Gateways. Private application subnets host EKS worker nodes which need outbound internet access via NAT to pull container images or hit third-party APIs, but must not be directly reachable from the internet. Private database subnets are completely isolated without any route to NAT Gateways or Internet Gateways, ensuring database instances cannot leak to or be accessed from the internet under any circumstances."*

---

### Q2: How does GitHub Actions authenticate to AWS without static access keys?
**Answer**:
*"We implemented OpenID Connect (OIDC) identity federation. When a workflow runs, GitHub's OIDC provider issues a signed JWT token. The runner calls `sts:AssumeRoleWithWebIdentity`, presenting this token to AWS STS. AWS verifies GitHub's cryptographic signature and validates trust conditions (such as repository name and branch). Once validated, STS issues temporary IAM credentials valid for 1 hour. This completely eliminates the threat of leaked static AWS access keys."*

---

### Q3: What is the difference between a Liveness Probe and a Readiness Probe?
**Answer**:
*"A Liveness Probe checks if the container process is alive and healthy. If it fails, Kubelet restarts the container. A Readiness Probe checks if the application is ready to accept incoming user traffic. In ShopNest, our backend readiness probe `/readyz` executes a `SELECT 1` database query. If the database is unreachable or slow, the readiness probe fails and Kubernetes immediately removes the pod from the Service endpoints so users don't see 500 errors, without restarting the pod prematurely."*

---

### Q4: How did you configure Terraform remote state locking without DynamoDB?
**Answer**:
*"In Terraform 1.10+, HashiCorp introduced native S3 state lockfiles via the `use_lockfile = true` backend parameter. S3 handles lock acquisition and release natively using S3 conditional writes. This eliminates the need to provision, pay for, and manage IAM permissions for a separate DynamoDB table."*

---

### Q5: How do you prevent flapping or thrashing during Horizontal Pod Autoscaling?
**Answer**:
*"Through the HPA `behavior` configuration. We set `stabilizationWindowSeconds: 300` for `scaleDown`. If traffic briefly pauses for a minute before another surge, the HPA will wait 5 minutes before terminating any pods. Meanwhile, `scaleUp` has `stabilizationWindowSeconds: 0`, enabling immediate scale-out when CPU spikes occur."*

---

### Q6: What is the purpose of PodDisruptionBudgets (PDB)?
**Answer**:
*"A PDB limits the number of pods of a replicated application that can be down simultaneously during voluntary disruptions, such as node draining for EKS AMI upgrades or node autoscaling. We set `maxUnavailable: 1` so that at least one replica is always serving user traffic during maintenance."*

---

### Q7: Why did you choose Multi-AZ RDS for production, and how does failover work?
**Answer**:
*"Multi-AZ provides high availability and automatic failover without data loss. AWS synchronously replicates data from the primary DB instance to a standby replica in a second Availability Zone. If the primary fails, RDS automatically updates the database DNS record to point to the standby replica within 60 seconds. Our application's SQLAlchemy connection pool catches the disconnect and reconnects seamlessly."*

---

### Q8: How do you route traffic directly to pod IPs with the AWS Load Balancer Controller?
**Answer**:
*"By specifying `alb.ingress.kubernetes.io/target-type: ip`. Because Amazon EKS uses the AWS VPC CNI plugin, every Kubernetes pod receives a secondary private IP address directly from the VPC subnet. The AWS ALB target group registers pod IPs directly rather than using EC2 NodePorts, avoiding double-hop network latency."*

---

### Q9: What security measures did you implement for your Docker containers?
**Answer**:
*"First, multi-stage builds to minimize image size and eliminate build tools from runtime. Second, running as an unprivileged user (UID `10001` for backend, UID `101` for frontend) and dropping all default Linux capabilities (`drop: ALL`). Third, running automated vulnerability scans using Trivy in CI before pushing images to Amazon ECR."*

---

### Q10: How do Kubernetes NetworkPolicies enforce Zero Trust?
**Answer**:
*"By default, all pods in a Kubernetes cluster can communicate with each other. We applied a `default-deny-all` NetworkPolicy that blocks all ingress and egress. We then explicitly created ingress rules allowing only frontend pods and Prometheus to access backend port 8000, and egress rules allowing the backend to only talk to PostgreSQL on port 5432 and CoreDNS on port 53."*

---

### Q11: How do you handle secrets securely in Kubernetes?
**Answer**:
*"We store master credentials in AWS Secrets Manager encrypted with KMS. In production, we use the AWS Secrets Store CSI Driver or External Secrets Operator to synchronize secrets directly from Secrets Manager into Kubernetes Secrets in memory, ensuring credentials are never committed to version control or stored in git repositories."*

---

### Q12: Why did you create an S3 Gateway Endpoint in the VPC?
**Answer**:
*"Two reasons: cost and performance. Traffic between private subnets and S3 would otherwise traverse NAT Gateways, incurring hourly NAT charges and $0.045 per GB data processing fees. The S3 Gateway Endpoint is completely free and routes S3 traffic directly over AWS private networks with lower latency."*

---

### Q13: What are the differences between your Dev and Prod Terraform configurations?
**Answer**:
*"Cost optimization vs high availability. Dev uses a single shared NAT Gateway, burstable `t3.medium` worker nodes, single-AZ `db.t4g.micro` RDS, mutable ECR tags, and 7-day backups. Prod uses 3 dedicated NAT Gateways (one per AZ), `m5.large` nodes with topology spread constraints, Multi-AZ `db.t4g.small` RDS with deletion protection, immutable ECR tags, and 30-day point-in-time recovery."*

---

### Q14: How does your CI/CD pipeline ensure zero downtime during production updates?
**Answer**:
*"Through Kubernetes RollingUpdate parameters (`maxSurge: 1, maxUnavailable: 0`). When a new image is deployed, Kubernetes starts a new pod alongside existing pods. Traffic continues flowing to old pods until the new pod passes both startup and readiness checks. Only then does Kubernetes terminate the old pod."*

---

### Q15: What are the Four Golden Signals of monitoring and how are they tracked?
**Answer**:
*"Latency, Traffic, Errors, and Saturation. In ShopNest:
1. Latency: `shopnest_http_request_duration_seconds` histogram (p95 latency).
2. Traffic: `shopnest_http_requests_total` rate per second.
3. Errors: 5xx status code count percentage over total requests.
4. Saturation: Node and RDS CPU / Memory utilization percentages."*

---

### Q16: How do you diagnose a pod in `CrashLoopBackOff` state?
**Answer**:
*"First, run `kubectl describe pod <name>` to check exit code (e.g., 137 for OOMKilled, 1 for runtime exceptions). Second, run `kubectl logs <name> --previous` to see the stack trace or fatal log emitted by the container right before it crashed. Third, verify that required ConfigMaps and Secrets exist."*

---

### Q17: What does `use_lockfile = true` do in the S3 backend?
**Answer**:
*"It enables Terraform's native S3 state locking mechanism introduced in v1.10. It writes a `.tflock` file directly into the S3 bucket using S3 PutObject with conditional expressions, ensuring two engineers or CI pipelines cannot run concurrent modifications and corrupt the state file."*

---

### Q18: What is the purpose of the Ansible configuration in this repository?
**Answer**:
*"Ansible manages host-level configuration and security baseline hardening for virtual machines outside Kubernetes, such as Bastion jump hosts. It enforces SSH tightening (disabling root login and password authentication), installs fail2ban, configures UFW firewall rules, applies kernel sysctl tweaks, and installs Prometheus node_exporter."*

---

### Q19: What is the difference between RTO and RPO?
**Answer**:
*"RPO (Recovery Point Objective) is the maximum acceptable amount of data loss measured in time. Our target is <= 5 minutes. RTO (Recovery Time Objective) is the maximum acceptable duration to restore service after an outage. Our target is <= 15 minutes."*

---

### Q20: What happens if an entire AWS Availability Zone goes down?
**Answer**:
*"The Application Load Balancer detects that targets in that AZ are failing health checks and diverts 100% of traffic to the surviving AZs. The RDS Multi-AZ secondary standby in the healthy AZ is automatically promoted to primary within 60 seconds. In Kubernetes, pods scheduled across AZs via `topologySpreadConstraints` absorb the load, and HPA provisions additional replicas if capacity thresholds are exceeded."*
