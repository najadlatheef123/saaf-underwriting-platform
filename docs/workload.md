# Workload Characterization

## Application

The Underwriting Agent is a stateless FastAPI application packaged as a Docker container.

It exposes:

- POST /v1/items/process
- GET /healthz
- GET /readyz

The service:

- Reads metadata from PostgreSQL
- Reads borrower documents from Amazon S3
- Calls Anthropic API or AWS Bedrock
- Sends borrower emails using Amazon SES
- Produces audit records
- Uses OpenTelemetry for instrumentation

## Workload Characteristics

- Stateless
- Containerized
- Horizontally scalable
- No shared filesystem
- Moderate burst traffic
- Financial data
- PII
- Production availability target: 99.9%

## Platform Goals

- Operational simplicity
- High availability
- Secure by default
- Cost conscious
- Observable
- Easily reproducible through Infrastructure as Code
