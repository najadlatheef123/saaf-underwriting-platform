locals {
  common_tags = merge(
    var.tags,
    {
      Module = "iam"
    }
  )

  github_oidc_provider_arn = coalesce(
    var.github_oidc_provider_arn,
    try(data.aws_iam_openid_connect_provider.github[0].arn, null)
  )
}
