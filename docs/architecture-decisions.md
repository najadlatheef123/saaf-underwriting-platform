# Architecture Decision Records (ADR)

## Overview

This document captures the significant architectural decisions made while designing the production infrastructure for the Saaf Underwriting Agent.

Each decision records the context, the chosen solution, alternatives considered, and the reasoning behind the final selection.

The goal is to document engineering intent, making future maintenance and architectural evolution easier.

---

# ADR-001

## Title

Container Orchestration Platform

---

### Decision

Use **Amazon ECS on AWS Fargate**.

---

### Status

Accepted

---

### Context

The underwriting agent is implemented as a single containerized FastAPI application.

The workload characteristics include:

- Stateless application
- HTTP API
- Moderate traffic
- AWS-native deployment
- Minimal operational overhead

---

### Alternatives Considered

- Amazon EKS
- Amazon ECS on EC2

---

### Rationale

Amazon ECS Fargate provides:

- Fully managed container orchestration
- No EC2 management
- Native AWS integrations
- Reduced operational complexity
- Automatic scaling
- Faster platform maintenance

Kubernetes introduces operational complexity that is not currently justified by the workload.

---

### Consequences

Positive:

- Simpler operations
- Lower maintenance
- Faster deployments
- Improved operational efficiency

Trade-off:

- Less orchestration flexibility than Kubernetes

---

# ADR-002

## Title

Database Platform

---

### Decision

Use **Amazon RDS PostgreSQL**.

---

### Status

Accepted

---

### Context

The application requires a transactional relational database.

Requirements include:

- High availability
- Automated backups
- Point-in-Time Recovery
- PostgreSQL compatibility

---

### Alternatives Considered

- Amazon Aurora PostgreSQL
- Self-managed PostgreSQL on EC2

---

### Rationale

Amazon RDS provides all required functionality while minimizing operational effort.

Aurora's advanced capabilities are not currently required.

---

### Consequences

Positive

- Lower operational complexity
- Managed backups
- Managed patching
- Multi-AZ support

Trade-off

Aurora would provide greater scalability for significantly larger workloads.

---

# ADR-003

## Title

Network Topology

---

### Decision

Deploy within a dedicated VPC spanning **two Availability Zones**.

Each Availability Zone contains:

- Public subnet
- Private application subnet
- Private database subnet

---

### Status

Accepted

---

### Context

The platform requires:

- High availability
- Secure network segmentation
- Private compute
- Private database

---

### Alternatives Considered

- Single Availability Zone
- Three Availability Zones

---

### Rationale

Two Availability Zones provide an appropriate balance between:

- Availability
- Cost
- Complexity

A third Availability Zone introduces additional infrastructure complexity without proportional business value.

---

### Consequences

Positive

- High availability
- Fault tolerance
- Lower networking complexity

Trade-off

Slightly lower resilience than a three-AZ deployment.

---

# ADR-004

## Title

Secret Management

---

### Decision

Use **AWS Secrets Manager**.

---

### Status

Accepted

---

### Context

The application requires secure storage of:

- Database credentials
- Anthropic API key
- Future third-party credentials

---

### Alternatives Considered

- AWS Systems Manager Parameter Store
- Environment variables
- Static configuration files

---

### Rationale

Secrets Manager provides:

- Native secret rotation
- Secret versioning
- IAM integration
- Cross-region replication
- Purpose-built credential management

Parameter Store remains suitable for application configuration but not sensitive credentials.

---

### Consequences

Positive

- Improved security
- Reduced credential exposure
- Easier secret lifecycle management

Trade-off

Higher cost compared to Parameter Store.

---

# ADR-005

## Title

Object Storage

---

### Decision

Use **Amazon S3** for borrower documentation.

---

### Status

Accepted

---

### Context

Borrower documents are unstructured files that require durable, highly available object storage.

---

### Alternatives Considered

- PostgreSQL BLOB storage
- Amazon EFS

---

### Rationale

Amazon S3 provides:

- High durability
- Virtually unlimited scalability
- Versioning
- Lifecycle management
- Native AWS integration

Large documents should not be stored within the relational database.

---

### Security Controls

The bucket should implement:

- Block Public Access
- Server-side encryption
- Versioning
- Bucket policies
- Least privilege IAM
- Lifecycle policies
- Access logging
- TLS-only access
- KMS encryption
- Object ownership enforcement

---

### Consequences

Positive

- Durable storage
- Cost-effective scalability
- Operational simplicity

Trade-off

Application must manage object references separately from relational data.

---

# ADR-006

## Title

Encryption Strategy

---

### Decision

Use **AWS Key Management Service (KMS)**.

---

### Status

Accepted

---

### Context

The application processes financial information and borrower documentation requiring encryption.

---

### Resources Protected

Encryption at rest:

- Amazon RDS
- Amazon S3
- AWS Secrets Manager
- CloudWatch Log Groups

Encryption in transit:

- Client to ALB
- ALB to ECS
- ECS to PostgreSQL
- ECS to S3
- ECS to Secrets Manager
- ECS to Anthropic API
- ECS to SES

---

### Rationale

AWS KMS provides centralized key management while integrating natively with managed AWS services.

Customer-managed keys are recommended for highly sensitive financial data.

---

### Consequences

Positive

- Centralized encryption
- Auditability
- Regulatory support

Trade-off

Additional KMS operational considerations.

---

# ADR-007

## Title

Observability Platform

---

### Decision

Use **Amazon CloudWatch**.

---

### Status

Accepted

---

### Context

The platform requires centralized operational visibility.

---

### Alternatives Considered

- Prometheus
- Grafana
- ELK Stack

---

### Rationale

CloudWatch integrates natively with:

- ECS
- RDS
- ALB
- CloudWatch Logs
- CloudWatch Alarms

No additional monitoring infrastructure is required.

---

### Monitoring Strategy

CloudWatch provides:

Logs

- Application logs
- Infrastructure logs

Metrics

- ECS CPU
- ECS Memory
- ALB latency
- RDS metrics

Alarms

- High CPU
- High Memory
- Database failures
- ECS failures
- HTTP 5XX
- Unhealthy targets

---

### Consequences

Positive

- Fully managed
- Native AWS integration
- Reduced operational overhead

Trade-off

Less flexible than Prometheus for multi-cloud environments.

---

# ADR-008

## Title

Infrastructure as Code

---

### Decision

Use **Terraform**.

---

### Status

Accepted

---

### Context

Infrastructure should be:

- Repeatable
- Version controlled
- Reviewable
- Automated

---

### Alternatives Considered

- AWS CloudFormation
- AWS CDK
- Manual provisioning

---

### Rationale

Terraform provides:

- Cloud-agnostic workflows
- Mature module ecosystem
- Strong community support
- Declarative infrastructure
- Reusable modules

---

### Consequences

Positive

- Infrastructure consistency
- Reduced configuration drift
- Easier peer review

Trade-off

Requires Terraform state management.

---

# ADR-009

## Title

Application Architecture

---

### Decision

Maintain a synchronous request-response architecture.

---

### Status

Accepted

---

### Alternatives Considered

- Amazon SQS
- EventBridge
- Event-driven architecture

---

### Rationale

The underwriting agent processes one request at a time and immediately returns a result.

Introducing asynchronous messaging would increase complexity without addressing a current business requirement.

Future workload characteristics may justify introducing SQS for background processing or EventBridge for event-driven workflows.

---

### Consequences

Positive

- Simpler architecture
- Easier debugging
- Lower operational overhead

Trade-off

Long-running requests occupy application resources until completion.

---

# Summary

The architecture intentionally favors **operational simplicity over architectural complexity**.

Every decision was evaluated against four primary objectives:

- Security
- Reliability
- Maintainability
- Cost efficiency

Additional complexity should only be introduced when justified by measurable business requirements.