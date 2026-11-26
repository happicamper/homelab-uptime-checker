github_oidc_roles = {
  "homelab-uptimeChecker-github-ecrPush" = {
    ecr_repo      = ["homelab/uptime-checker"]
    oidc_subjects = ["repo:happicamper@18710305/homelab-uptime-checker@1462611511:ref:refs/heads/main"]
    tags = {
      environment = "homelab"
      project     = "homelab"
    }
  }
}

ecr_repositories = {
  uptime-checker = {
    repository_name = "homelab/uptime-checker"
    retention_count = 3
  }
}