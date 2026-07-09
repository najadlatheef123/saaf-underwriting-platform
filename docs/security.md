# Security Design

## Overview

Security is a foundational principle of the platform design. Since the underwriting agent processes financial information and Personally Identifiable Information (PII), the infrastructure follows a defense-in-depth strategy that combines network isolation, identity-based access control, encryption, and continuous monitoring.

The platform follows AWS security best practices while adhering to the principle of least privilege.

---

# Security Principles

The infrastructure is designed around the following principles:

- Least Privilege Access
- Secure by Default
- Defense in Depth
- Encryption Everywhere
- Immutable Infrastructure
- Continuous Monitoring
- Comprehensive Auditability

---

# Network Security

The platform is deployed inside a dedicated Amazon VPC spanning two Availability Zones.

Resources are segmented into three network tiers:

## Public Tier

Contains only internet-facing resources.

Resources:

- Application Load Balancer

No application workloads or databases are deployed within public subnets.

---

## Private Application Tier

Contains the ECS Fargate tasks running the underwriting application.

Characteristics:

- No public IP addresses
- Internet access only through NAT Gateway
- Receives traffic exclusively from the Application Load Balancer

---

## Private Database Tier

Contains Amazon RDS PostgreSQL.

Characteristics:

- Completely isolated
- No direct internet connectivity
- Accessible only from the ECS Security Group

---

# Security Groups

Network communication follows strict allow-list rules.

| Source | Destination | Port | Purpose |
|---------|-------------|------|---------|
| Internet | ALB | 443 | HTTPS |
| ALB | ECS Tasks | 8080 | Application Traffic |
| ECS Tasks | PostgreSQL | 5432 | Database Connectivity |

All other inbound traffic is denied by default.

---

# Identity and Access Management

IAM follows the principle of least privilege.

The platform uses dedicated IAM roles instead of long-lived credentials.

## ECS Task Execution Role

Responsibilities:

- Pull container images
- Publish logs to CloudWatch

No application permissions are granted.

---

## ECS Task Role

Responsibilities:

- Read secrets from AWS Secrets Manager
- Read borrower documents from Amazon S3
- Send borrower emails using Amazon SES
- Access AWS Bedrock (future) if configured

Permissions are scoped only to the resources required by the application.

---

## CI/CD Role

Future deployments should use GitHub Actions with OpenID Connect (OIDC) federation.

This eliminates the need for long-lived AWS access keys.

---

# Secrets Management

Application secrets are stored in AWS Secrets Manager.

Examples include:

- Database credentials
- Anthropic API key
- Future third-party API credentials

Secrets are injected into ECS tasks during runtime.

No secrets are stored in:

- Source code
- Terraform variables
- GitHub repository
- Container images

Automatic secret rotation should be enabled where supported.

---

# Encryption

## Encryption at Rest

The following resources are encrypted using AWS Key Management Service (KMS):

- Amazon RDS PostgreSQL
- Amazon S3
- AWS Secrets Manager
- CloudWatch Log Groups

Customer-managed KMS keys are recommended for resources containing financial or personally identifiable information.

---

## Encryption in Transit

All communication uses TLS encryption.

Examples include:

- Client → Application Load Balancer
- ALB → ECS
- ECS → PostgreSQL
- ECS → Amazon S3
- ECS → Anthropic / AWS Bedrock
- ECS → Amazon SES

AWS Certificate Manager manages TLS certificates for public endpoints.

---

# Data Protection

Borrower documentation is stored within Amazon S3.

The bucket is configured with:

- Block Public Access
- Server-Side Encryption
- Versioning
- Lifecycle Policies
- Least-Privilege Bucket Policies

Direct public access to borrower documents is prohibited.

---

# Logging and Audit

Operational visibility is provided through Amazon CloudWatch.

Captured information includes:

- Application Logs
- Infrastructure Metrics
- ECS Events
- RDS Events
- Application Health Checks

Sensitive information such as API keys, authentication tokens, and borrower data should never be written to application logs.

---

# Monitoring

CloudWatch Alarms monitor critical platform health indicators including:

- ECS Task Health
- CPU Utilization
- Memory Utilization
- Application Errors
- RDS Availability
- Storage Capacity
- ALB Target Health

Alerts should be integrated with Amazon SNS or an incident management platform in future iterations.

---

# Compliance Considerations

The underwriting platform processes financial information and Personally Identifiable Information (PII).

Accordingly, the infrastructure is designed with the following considerations:

- Encryption at rest
- Encryption in transit
- Least privilege IAM
- Audit logging
- Secure secret management
- Network isolation

These controls provide a strong foundation for supporting common compliance frameworks such as SOC 2, PCI DSS (where applicable), and organizational security policies.

---

# Future Enhancements

Potential future security improvements include:

- AWS WAF for application-layer protection
- AWS Shield Advanced for enhanced DDoS mitigation
- Amazon GuardDuty for threat detection
- AWS Security Hub for centralized security posture management
- AWS Config for continuous compliance monitoring
- IAM Access Analyzer
- Cross-region secret replication
- Automated compliance scanning within the CI/CD pipeline

---

# Security Summary

The platform adopts a layered security model combining network segmentation, strong identity controls, encryption, centralized secret management, and continuous monitoring.

Security controls are implemented as part of the infrastructure itself rather than relying on application developers, ensuring a consistent and repeatable security posture across all environments.
