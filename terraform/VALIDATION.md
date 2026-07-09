# Validation

```bash
cd terraform
terraform fmt -recursive -check

for env in dev staging prod; do
  cd environments/$env
  terraform init -backend=false
  terraform validate
  cd ../..
done
```

## With AWS credentials

```bash
cd environments/dev
terraform plan \
  -var='owner=platform-team' \
  -var='repository=saaf/devops-build-exercise' \
  -var='acm_certificate_arn=arn:aws:acm:us-east-1:123456789012:certificate/00000000-0000-0000-0000-000000000001'
```

Staging/prod require `container_image` and `ecr_repository_arn`. Prod requires `cost_center`.

## Known limitations

- Local state only (remote backend commented in `versions.tf`)
- `terraform plan` requires valid AWS credentials
- GitHub OIDC provider must exist in account if `github_repository` is set
