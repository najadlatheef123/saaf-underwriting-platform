# Runbook: Database Connectivity Failure

## Purpose

This runbook describes the investigation and recovery procedure for database connectivity failures affecting the Saaf Underwriting Agent running on Amazon ECS Fargate.

The goal is to restore service as quickly as possible while minimizing customer impact and preserving data integrity.

---

# Impact

Possible symptoms include:

- API requests returning HTTP 500 responses
- `/readyz` endpoint reporting unhealthy
- ECS tasks repeatedly failing health checks
- Application logs showing PostgreSQL connection failures
- Increased API latency
- Elevated Application Load Balancer 5XX errors

Business impact:

- Underwriting requests cannot be processed.
- Loan processing is delayed.
- Borrower communications may not be generated.
- Operational teams may experience increased support volume.

---

# Detection

The issue may be detected through one or more of the following:

## CloudWatch Alarms

- RDS DatabaseConnections
- RDS CPUUtilization
- RDS FreeStorageSpace
- ECS Task Health
- ALB Target Health
- ALB HTTPCode_Target_5XX_Count

## ECS

- Service events
- Task restart events

## Application

```
GET /readyz
```

returns

```
503 Service Unavailable
```

---

# Initial Assessment

Determine the scope of the outage.

Questions to answer:

- Is the failure affecting all ECS tasks?
- Is the database reachable?
- Is the database accepting connections?
- Is the issue isolated to a single Availability Zone?
- Did the issue begin immediately after a deployment?
- Are credentials still valid?

---

# Investigation

## Step 1

Check ECS Service status.

Verify:

- Desired Task Count
- Running Task Count
- Failed Tasks
- Recent ECS Events

Expected result:

All desired tasks should be healthy.

---

## Step 2

Review ECS application logs.

Check CloudWatch Logs for:

- timeout
- connection refused
- authentication failed
- SSL errors
- DNS resolution failures

---

## Step 3

Verify RDS Status.

Confirm:

- Database Status = Available
- Multi-AZ Failover not in progress
- Storage available
- CPU utilization
- Connection count

---

## Step 4

Validate Security Groups.

Confirm:

- ECS Security Group is allowed to reach PostgreSQL port 5432.
- No recent Security Group modifications.

---

## Step 5

Verify Secrets Manager.

Confirm:

- Secret exists.
- Latest version is active.
- ECS Task Role has permission to retrieve the secret.
- Secret value matches the database credentials.

---

## Step 6

Validate DNS Resolution.

From an ECS task verify:

- RDS endpoint resolves successfully.
- Endpoint has not changed unexpectedly.

---

# Recovery Procedure

Recovery depends on the identified root cause.

---

## Scenario 1

Database Restart

Action:

Allow RDS to complete restart.

Monitor:

- Database Status
- ECS readiness checks

Expected Result:

Application recovers automatically.

---

## Scenario 2

Credential Failure

Action:

- Verify Secrets Manager value.
- Update secret if necessary.
- Force new ECS deployment.

Expected Result:

New tasks retrieve updated credentials.

---

## Scenario 3

Security Group Misconfiguration

Action:

Restore Security Group rules.

Required access:

```
ECS Security Group

↓

TCP 5432

↓

RDS Security Group
```

---

## Scenario 4

Database Exhausted Connections

Action:

- Identify long-running sessions.
- Terminate idle connections if appropriate.
- Increase connection pool limits if required.
- Evaluate need for Amazon RDS Proxy.

---

## Scenario 5

Infrastructure Failure

If Multi-AZ failover occurred:

- Wait for RDS endpoint to recover.
- Verify ECS task connectivity.
- Confirm application health.

---

# Verification

Verify the following after recovery.

## Health

```
GET /healthz
```

Returns:

```
200 OK
```

---

```
GET /readyz
```

Returns:

```
200 OK
```

---

## ECS

- Desired Tasks = Running Tasks
- No task failures
- Stable service

---

## RDS

- Status = Available
- CPU within normal limits
- Storage healthy
- Connections normal

---

## CloudWatch

Verify alarms return to OK state.

---

## Application

Process a sample underwriting request.

Expected Result:

- Request succeeds.
- Audit record created.
- No application errors.

---

# Post-Incident Actions

After service restoration:

1. Record timeline of events.
2. Capture CloudWatch metrics.
3. Preserve application logs.
4. Document root cause.
5. Identify preventive actions.
6. Update monitoring if required.
7. Review capacity planning.
8. Update this runbook if gaps were discovered.

---

# Prevention

Recommended long-term improvements:

- Enable automated credential rotation.
- Improve CloudWatch dashboards.
- Add synthetic health checks.
- Review database connection pooling.
- Periodically test Multi-AZ failover.
- Review alarm thresholds quarterly.

---

# References

- docs/security.md
- docs/operations.md
- terraform/modules/rds
- terraform/modules/secrets_manager

