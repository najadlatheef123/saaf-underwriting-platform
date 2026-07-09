# Architecture Assumptions

## Overview

Every infrastructure design is based on a set of assumptions regarding workload characteristics, operational constraints, security requirements, and future growth.

Making these assumptions explicit improves maintainability, provides architectural context for future engineers, and ensures design decisions are evaluated against the intended operating environment.

This document records the assumptions made while designing the AWS platform for the Saaf Underwriting Agent.

---

# Business Assumptions

## Single Application

The workload consists of a single containerized underwriting-assist service.

The platform is not currently intended to host multiple independent applications or microservices.

---

## Moderate Traffic

The application is expected to experience predictable business traffic rather than extremely high or unpredictable request volumes.

Current sizing assumes:

- Moderate concurrent users
- Moderate API throughput
- Predictable scaling patterns

---

## Stateless Application

Application containers are assumed to be stateless.

Persistent data is stored externally within managed AWS services.

Application instances can therefore be replaced without data loss.

---

## Synchronous Processing

The application currently processes requests synchronously.

No requirements currently exist for:

- Background workers
- Event processing
- Message queues
- Batch processing

Future asynchronous workflows may justify introducing Amazon SQS or EventBridge.

---

# Infrastructure Assumptions

## Single AWS Region

The platform is designed for deployment within a single AWS Region.

Reasons include:

- Reduced operational complexity
- Lower infrastructure cost
- Simpler disaster recovery strategy

Multi-region deployment has been intentionally deferred.

---

## Two Availability Zones

The VPC spans two Availability Zones.

This provides:

- High availability
- Managed database failover
- Load balancing
- Fault tolerance

without introducing unnecessary networking complexity.

---

## ECS Fargate

Containers are deployed using Amazon ECS on AWS Fargate.

No Kubernetes cluster is assumed.

No EC2 worker nodes are required.

---

## Managed AWS Services

AWS managed services are preferred wherever practical.

Examples include:

- Amazon ECS
- Amazon RDS
- Amazon S3
- AWS Secrets Manager
- Amazon CloudWatch

The objective is to minimize operational overhead.

---

# Database Assumptions

## PostgreSQL

PostgreSQL is assumed to remain the primary relational database.

The application does not currently require:

- Global databases
- Multi-master replication
- Distributed SQL

---

## Moderate Database Throughput

Current workload assumptions do not justify:

- Aurora PostgreSQL
- Database sharding
- Read replicas

These options remain future enhancements.

---

# Storage Assumptions

## Amazon S3

Borrower documentation is stored in Amazon S3.

The application does not permanently store documents within PostgreSQL.

This keeps the relational database optimized for transactional workloads.

---

# Networking Assumptions

## Private Compute

Application containers execute within private subnets.

Only the Application Load Balancer is publicly accessible.

---

## Controlled Internet Access

Outbound Internet access is limited to approved destinations such as:

- Anthropic API
- Amazon SES
- Required AWS endpoints

All inbound application traffic passes through the Application Load Balancer.

---

# Security Assumptions

## Least Privilege

IAM permissions follow least-privilege principles.

Applications receive only the permissions required to perform their intended function.

---

## Secrets Management

Application credentials are managed through AWS Secrets Manager.

Secrets are never embedded within:

- Source code
- Container images
- Terraform variables
- Git repositories

---

## Encryption

Persistent application data is encrypted using AWS Key Management Service (KMS).

TLS is assumed for all network communication.

---

# Operational Assumptions

## Infrastructure as Code

Infrastructure changes are expected to occur exclusively through Terraform.

Manual console modifications are discouraged.

---

## CI/CD

Infrastructure and application changes are expected to be validated through GitHub Actions before promotion.

---

## Monitoring

Amazon CloudWatch provides:

- Metrics
- Logs
- Dashboards
- Alarms

No external monitoring platform is assumed.

---

## Auto Scaling

Amazon ECS Service Auto Scaling manages application capacity.

Manual scaling is considered an operational exception.

---

# Disaster Recovery Assumptions

The platform assumes:

- Single-region deployment
- Multi-AZ availability
- Automated database backups
- Point-in-Time Recovery

Cross-region disaster recovery is intentionally outside the scope of this implementation.

---

# AI Integration Assumptions

The underwriting service communicates with an external Large Language Model provider.

Current implementation assumes:

- Anthropic API availability
- Reliable outbound Internet connectivity
- Secure API key management through AWS Secrets Manager

The application can support AWS Bedrock in the future if organizational requirements change.

---

# Future Growth Assumptions

Future growth may introduce requirements for:

- Amazon SQS
- Amazon EventBridge
- AWS WAF
- Amazon ElastiCache
- Multi-region deployment
- Blue/Green deployments
- OpenTelemetry
- Amazon EKS

These capabilities have intentionally been excluded until justified by business requirements.

---

# Summary

The architecture documented within this repository is intentionally conservative.

Design decisions prioritize:

- Operational simplicity
- Security
- Reliability
- Maintainability
- Cost awareness

Should any of the assumptions documented here change, the architecture should be re-evaluated to ensure it continues to meet the application's functional and operational requirements.
