# ShopNest – Security Testing & Compliance Verification

## 1. Secret Scanning & Leak Prevention
- Continuous scanning for accidental AWS access keys, private keys, or passwords.
- Helper test: `bash tests/security/test_secret_patterns.sh`.

## 2. Container Security Auditing
- Enforces non-root execution (`USER` directive present).
- Minimal base image verification.
- Helper test: `bash tests/security/test_dockerfile_security.sh`.

## 3. Infrastructure as Code Scanning
- Verification that S3 buckets have public access blocked and server-side encryption enabled.
- RDS storage encryption with KMS customer-managed keys verified.
- EKS cluster envelope encryption verified.
