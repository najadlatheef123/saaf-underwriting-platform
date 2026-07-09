# Architecture Trade-offs

## Overview

Every production architecture represents a series of engineering trade-offs rather than absolute right or wrong decisions. The objective of this implementation was to build the simplest architecture capable of satisfying the application's current functional and non-functional requirements while preserving a clear path for future evolution.

This document summarizes the major alternatives considered during the design process and the reasoning behind the final decisions.

---

# ECS Fargate vs Amazon EKS

## Selected

Amazon ECS Fargate

---

## Alternatives Considered

Amazon EKS

---

## Why ECS Fargate?

The application consists of a single stateless containerized service with moderate infrastructure complexity.

Amazon ECS Fargate provides:

- Fully managed container orchestration
- No worker node management
- Native AWS integration
- Simplified operational model
- Lower operational overhead
- Faster onboarding for new engineers

The operational cost of maintaining a Kubernetes control plane and worker nodes cannot be justified for the current workload.

---

## Why Not Amazon EKS?

Although Kubernetes offers:

- Greater workload portability
- Rich ecosystem
- Advanced scheduling
- Extensive customization

these benefits are offset by:

- Increased operational complexity
- Higher maintenance effort
- Cluster lifecycle management
- Additional security considerations
- Higher infrastructure cost

Current workload requirements do not justify these trade-offs.

---

# ECS Fargate vs ECS on EC2

## Selected

Amazon ECS Fargate

---

## Why?

Fargate removes responsibility for:

- EC2 provisioning
- OS patching
- AMI management
- Capacity planning
- Instance scaling

This allows engineering effort to focus on application delivery rather than infrastructure maintenance.

---

## Trade-off

Higher compute cost per vCPU compared to EC2.

Accepted because operational simplicity provides greater long-term value.

---

# Amazon RDS PostgreSQL vs Amazon Aurora PostgreSQL

## Selected

Amazon RDS PostgreSQL

---

## Why?

Current workload characteristics:

- Moderate transaction volume
- Single application
- Limited concurrent users
- Standard PostgreSQL compatibility

Amazon RDS provides:

- Multi-AZ
- Automated backups
- Point-in-Time Recovery
- Operational simplicity
- Lower cost

---

## Why Not Aurora?

Aurora becomes advantageous when workloads require:

- Extremely high throughput
- Global databases
- Rapid read scaling
- Sub-second failover

The underwriting service does not currently exhibit these requirements.

---

# CloudWatch vs Prometheus

## Selected

Amazon CloudWatch

---

## Why?

CloudWatch provides native integration with:

- ECS
- ALB
- RDS
- CloudWatch Logs
- CloudWatch Alarms

No additional monitoring infrastructure is required.

---

## Why Not Prometheus?

Prometheus introduces additional operational responsibilities including:

- Metric scraping
- Storage management
- AlertManager
- Service discovery
- Grafana infrastructure

These responsibilities are unnecessary for the current AWS-native workload.

---

# Secrets Manager vs Systems Manager Parameter Store

## Selected

AWS Secrets Manager

---

## Why?

The application stores sensitive credentials including:

- Database credentials
- Anthropic API key

Secrets Manager provides:

- Secret rotation
- Secret versioning
- Native IAM integration
- Cross-region replication
- Purpose-built secret management

---

## Why Not Parameter Store?

Parameter Store remains appropriate for:

- Application configuration
- Environment variables
- Feature flags

Sensitive credentials are better managed using Secrets Manager.

---

# Two Availability Zones vs Three Availability Zones

## Selected

Two Availability Zones

---

## Why?

The platform requires:

- High availability
- Fault tolerance
- Managed database failover

Two Availability Zones satisfy these requirements while minimizing:

- Infrastructure cost
- Routing complexity
- NAT Gateway cost
- Operational overhead

---

## Why Not Three?

A third Availability Zone provides incremental availability improvements but introduces additional complexity that is not proportional to the operational benefit for the current workload.

---

# Application Load Balancer vs API Gateway

## Selected

Application Load Balancer

---

## Why?

The application exposes a containerized HTTP API.

ALB provides:

- Layer 7 routing
- Native ECS integration
- Health checks
- TLS termination
- Cost-effective request routing

---

## Why Not API Gateway?

API Gateway excels for:

- Serverless workloads
- Request transformation
- Usage plans
- API monetization

These capabilities are not required for this workload.

---

# Synchronous Processing vs Amazon SQS

## Selected

Synchronous processing

---

## Why?

The application currently processes one underwriting request per API call.

The workload does not require:

- Queue buffering
- Background workers
- Eventual consistency
- Long-running asynchronous jobs

Maintaining a synchronous architecture reduces complexity.

---

## When Would SQS Be Introduced?

Future scenarios include:

- Long-running LLM inference
- Bulk document processing
- Retry workflows
- Email processing
- Event-driven architecture

---

# Single Region vs Multi-Region

## Selected

Single AWS Region

---

## Why?

The assignment focuses on a production-ready regional deployment.

A single-region architecture provides:

- Lower complexity
- Lower cost
- Simpler networking
- Easier operations

---

## Why Not Multi-Region?

Multi-region deployments introduce:

- Data replication
- DNS failover
- Cross-region networking
- Operational complexity
- Higher infrastructure costs

The application's availability requirements do not currently justify these trade-offs.

---

# NAT Gateway vs Public ECS Tasks

## Selected

Private ECS Tasks with NAT Gateway

---

## Why?

Application containers remain inaccessible from the public Internet.

Outbound Internet access is restricted to:

- Anthropic API
- Amazon SES
- Required AWS public services

This significantly reduces the attack surface.

---

## Trade-off

NAT Gateways increase infrastructure cost.

This cost is accepted in exchange for stronger security and private networking.

---

# Customer Managed KMS Keys vs AWS Managed Keys

## Selected

Customer Managed Keys for sensitive data.

---

## Why?

Customer Managed Keys provide:

- Key rotation control
- Fine-grained IAM
- Auditability
- Key policies
- Separation of duties

AWS Managed Keys remain appropriate for lower-risk workloads.

---

# Infrastructure as Code vs Manual Provisioning

## Selected

Terraform

---

## Why?

Infrastructure as Code provides:

- Repeatability
- Version control
- Peer review
- Automation
- Disaster recovery
- Reduced configuration drift

Manual infrastructure changes are discouraged.

---

# Design Philosophy

The architecture intentionally favors **pragmatic engineering over architectural complexity**.

Whenever multiple technically correct options existed, preference was given to the solution that:

- Reduced operational burden
- Improved maintainability
- Minimized unnecessary AWS services
- Followed AWS Well-Architected principles
- Could be easily understood by future Platform Engineers

The objective was not to maximize the number of AWS services used, but to deliver a secure, reliable, and maintainable production platform aligned with the application's actual requirements.
