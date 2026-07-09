# Operations Guide

## Overview

This document describes the day-to-day operational procedures for managing the Saaf Underwriting Agent platform. It provides guidance for routine operations, monitoring, deployments, scaling, backup management, security maintenance, and incident response.

The objective is to ensure the platform remains secure, reliable, observable, and maintainable throughout its lifecycle.

---

# Operational Objectives

The platform has been designed to achieve the following operational goals:

- High Availability
- Operational Simplicity
- Infrastructure Consistency
- Security by Default
- Automated Recovery
- Continuous Monitoring
- Repeatable Deployments

---

# Daily Operational Checks

The following items should be reviewed each business day.

## ECS Service

Verify:

- Desired Task Count equals Running Task Count
- No continuously restarting containers
- No failed deployments
- CPU utilization within expected range
- Memory utilization within expected range

---

## Application Load Balancer

Verify:

- Healthy Target Count
- Target Response Time
- HTTP 5XX Errors
- Request Count

---

## Amazon RDS

Verify:

- Database Status = Available
- CPU Utilization
- Free Storage Space
- Active Connections
- Backup Status

---

## Amazon S3

Verify:

- Bucket accessibility
- Versioning enabled
- Lifecycle rules functioning
- No unexpected public access

---

## CloudWatch

Review:

- Active alarms
- Application logs
- Infrastructure logs
- Dashboard health

---

# Monitoring Strategy

The platform uses Amazon CloudWatch as the primary monitoring solution.

Monitoring includes:

## Metrics

Infrastructure Metrics

- ECS CPU
- ECS Memory
- Running Task Count
- ALB Request Count
- ALB Latency
- RDS CPU
- RDS Connections
- Storage Utilization

---

## Logs

Application logs

Infrastructure logs

Deployment logs

Audit logs

---

## Alarms

Critical alarms include:

- ECS Service Failure
- High CPU
- High Memory
- Database Unavailable
- High HTTP 5XX
- Unhealthy Targets
- Low Storage Space

---

# Deployment Process

Infrastructure and application changes follow a Git-based workflow.

```
Developer

↓

GitHub

↓

Pull Request

↓

GitHub Actions

↓

Validation

↓

Merge

↓

Deployment
```

Each deployment is expected to complete the following validation stages:

- Terraform Format
- Terraform Validate
- TFLint
- Checkov
- Ruff
- Pytest
- Docker Build

Production deployments should only occur after successful validation.

---

# Scaling

Application scaling is handled automatically using Amazon ECS Service Auto Scaling.

Scaling is based on:

- CPU Utilization
- Memory Utilization

Configuration:

| Setting | Value |
|---------|------:|
| Minimum Tasks | 2 |
| Desired Tasks | 2 |
| Maximum Tasks | 10 |

Scaling thresholds should be reviewed periodically using production metrics.

---

# Backup Strategy

## Amazon RDS

Configured with:

- Automated Backups
- Point-in-Time Recovery
- Multi-AZ
- Automated Snapshots

Backup retention should align with organizational compliance requirements.

---

## Amazon S3

Protection mechanisms include:

- Versioning
- Server-side Encryption
- Lifecycle Policies

Critical borrower documents should not be permanently deleted without following organizational data retention policies.

---

# Security Operations

Routine security activities include:

- Review IAM permissions
- Review CloudWatch security events
- Rotate secrets where applicable
- Review Security Group rules
- Validate encryption settings
- Review audit logs

Any unexpected IAM permission changes should be investigated immediately.

---

# Secret Management

Application secrets are stored within AWS Secrets Manager.

Examples:

- Database credentials
- Anthropic API Key

Operational guidance:

- Never store secrets in Git.
- Never embed secrets within Docker images.
- Never expose secrets through Terraform variables.

Future implementations should enable automatic secret rotation.

---

# Patch Management

The platform minimizes patch management through the use of managed AWS services.

Areas requiring periodic updates include:

- Container base images
- Python dependencies
- Terraform modules
- GitHub Actions
- Docker images

Dependency updates should be validated in lower environments before production rollout.

---

# Logging

Application logs are centralized within Amazon CloudWatch Logs.

Logs should provide sufficient detail for:

- Incident investigation
- Troubleshooting
- Operational auditing
- Performance analysis

Sensitive information must never be written to application logs.

---

# Incident Management

When incidents occur:

1. Detect
2. Assess
3. Contain
4. Recover
5. Validate
6. Document
7. Perform Root Cause Analysis

Relevant operational procedures are documented under:

```
runbooks/
```

---

# Capacity Planning

Capacity should be reviewed periodically using historical CloudWatch metrics.

Areas to monitor include:

- CPU trends
- Memory trends
- Request volume
- Database growth
- Storage utilization

Scaling decisions should be based on observed workload patterns rather than assumptions.

---

# Disaster Recovery

Current strategy includes:

- Multi-AZ deployment
- Automated RDS backups
- Infrastructure as Code
- Reproducible Terraform deployments

Future enhancements may include:

- Cross-region disaster recovery
- Automated failover
- Regional backup replication

---

# Operational Documentation

The following documents support platform operations:

| Document | Purpose |
|----------|---------|
| request-flow.md | Request lifecycle |
| security.md | Security controls |
| tradeoffs.md | Design rationale |
| workload.md | Workload characteristics |
| runbooks/ | Incident response |
| terraform/README.md | Infrastructure implementation |

---

# Operational Principles

Platform operations are guided by the following principles:

- Automate repetitive tasks.
- Prefer managed AWS services.
- Monitor everything that matters.
- Keep infrastructure reproducible.
- Minimize manual intervention.
- Design for failure.
- Continuously improve operational processes.

---

# Summary

The platform has been designed to minimize operational overhead while maintaining a high standard of security, reliability, and observability.

Routine operational activities should emphasize proactive monitoring, infrastructure automation, and documented incident response procedures to ensure the platform remains resilient as the workload evolves.
