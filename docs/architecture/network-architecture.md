# ShopNest – Network Architecture Specification

## 1. VPC CIDR & Subnet Allocation

The ShopNest platform leverages a class B private CIDR block subdivided across three Availability Zones to prevent IP overlap and ensure high subnet capacity.

### Subnet Layout (Production: 10.100.0.0/16)

| Subnet Type | AZ | CIDR Block | Usable IPs | Purpose | Tags |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Public** | `us-east-1a` | `10.100.1.0/24` | 251 | ALB & NAT Gateway A | `kubernetes.io/role/elb=1` |
| **Public** | `us-east-1b` | `10.100.2.0/24` | 251 | ALB & NAT Gateway B | `kubernetes.io/role/elb=1` |
| **Public** | `us-east-1c` | `10.100.3.0/24` | 251 | ALB & NAT Gateway C | `kubernetes.io/role/elb=1` |
| **Private App** | `us-east-1a` | `10.100.11.0/24` | 251 | EKS Nodes & Pods | `kubernetes.io/role/internal-elb=1` |
| **Private App** | `us-east-1b` | `10.100.12.0/24` | 251 | EKS Nodes & Pods | `kubernetes.io/role/internal-elb=1` |
| **Private App** | `us-east-1c` | `10.100.13.0/24` | 251 | EKS Nodes & Pods | `kubernetes.io/role/internal-elb=1` |
| **Private DB** | `us-east-1a` | `10.100.21.0/24` | 251 | RDS Primary Instance | Isolated |
| **Private DB** | `us-east-1b` | `10.100.22.0/24` | 251 | RDS Standby Instance | Isolated |
| **Private DB** | `us-east-1c` | `10.100.23.0/24` | 251 | RDS Witness / Spare | Isolated |

## 2. Routing Tables & Egress Topology

1. **Public Route Table**:
   - Destination `0.0.0.0/0` routed to Internet Gateway (`igw-xxxx`).
   - Attached to all three public subnets.
2. **Private Application Route Tables** (3 dedicated route tables):
   - Destination `0.0.0.0/0` routed to the NAT Gateway within that respective AZ (`nat-xxxx`).
   - Attached to respective private application subnets.
   - S3 Gateway Endpoint prefix list route added automatically.
3. **Private Database Route Table**:
   - Contains only the local VPC route (`10.100.0.0/16 -> local`).
   - No internet route (`0.0.0.0/0`) exists, ensuring that database instances are impossible to address directly from the internet.

## 3. VPC Endpoints

To reduce NAT Gateway data processing costs and improve egress security, the following VPC endpoints are provisioned:
- **S3 Gateway Endpoint**: Routes S3 traffic directly over AWS private fiber without traversing NAT Gateways.
- **ECR API & DKR Interface Endpoints**: Enables private container image downloads.
- **CloudWatch Interface Endpoint**: Ensures metrics and logs stream securely without leaving AWS private networks.

## 4. VPC Flow Logs & Security Groups

- **VPC Flow Logs**: Captures all IP traffic (ACCEPT and REJECT) across VPC network interfaces and pushes them to `/aws/vpc/flow-logs/shopnest-*` CloudWatch log group.
- **Security Group Chaining**:
  - `ALB Security Group`: Allows port 80/443 from `0.0.0.0/0`.
  - `EKS Node Security Group`: Allows traffic only from `ALB Security Group` and intra-cluster communication.
  - `RDS Security Group`: Allows port 5432 ingress strictly from `EKS Node Security Group`.
