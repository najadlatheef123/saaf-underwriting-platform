1. Client sends HTTPS request

2. Route53 resolves DNS

3. ALB terminates TLS

4. ALB forwards request to ECS Target Group

5. ECS Task receives request

6. ECS authenticates with IAM Task Role

7. Reads secrets from Secrets Manager

8. Connects to PostgreSQL

9. Reads borrower documents from S3

10. Calls Anthropic or Bedrock

11. Writes audit record

12. Sends email through SES

13. Returns response

14. Metrics and logs sent to CloudWatch
