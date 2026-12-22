# 05 - Provider and version pinning

Terraform upgrades rapidly; cloud providers release weekly. Pinning makes upgrades a reviewed change instead of a surprise.

## Two kinds of pins

```hcl
terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

- `required_version` sets the minimum Terraform CLI. Every file in this pack requires `>= 1.5` because it uses `check` blocks, `import` blocks and importable `for_each` resources.
- `~>` is pessimistic constraint: `~> 6.0` allows `6.x` but not `7.0`; `~> 6.75` would allow `6.75+` only. Use two segments (`~> 6.0`) for major-version pinning.

| Provider folder | Source | Constraint used in this pack |
|---|---|---|
| [aws](../../aws/README.md) | `hashicorp/aws` | `~> 6.0` |
| [azure](../../azure/README.md) | `hashicorp/azurerm` | `~> 4.0` |
| [gcp](../../gcp/README.md) | `hashicorp/google` | `~> 6.0` |
| [kubernetes](../../kubernetes/README.md) | `hashicorp/kubernetes` | `~> 2.0` |
| [helm](../../helm/README.md) | `hashicorp/helm` | `~> 2.0` |
| [docker](../../docker/README.md) | `kreuzwerker/docker` | `~> 3.0` |
| [cloudflare](../../cloudflare/README.md) | `cloudflare/cloudflare` | `~> 4.0` |
| [github](../../github/README.md) | `integrations/github` | `~> 6.0` |
| [grafana](../../grafana/README.md) | `grafana/grafana` | `~> 3.0` |

Newer majors exist for several providers (for example azurerm 5.x, helm 3.x, cloudflare 5.x, docker 4.x, grafana 5.x). The pack deliberately stays on the majors its arguments were verified against. Each provider README states what to check before moving to the next major. Treat that upgrade as its own change with a plan review.

## Lock files

`terraform init` writes `.terraform.lock.hcl` recording the exact provider versions and checksums resolved for your platform.

This template pack **ignores** `.terraform.lock.hcl` in `.gitignore` because every example is a standalone starting point that should resolve the newest provider allowed by its constraint. When you promote an example into a real root module:

1. Remove `.terraform.lock.hcl` from your repository's `.gitignore`.
2. Commit the lock file produced by `terraform init`.
3. Run `terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=windows_amd64` so CI and every developer get identical checksums.
4. Upgrade with `terraform init -upgrade`, review the plan, and commit the lock change together.

## Provider configuration

- Configure providers once per root module, never inside shared child modules.
- Use `default_tags` (AWS), `default_labels`-style merges (GCP `labels`, Azure `tags`) so tags come from one place. See each provider README.
- Use aliases for multiple regions or clusters, and pass `providers = { kubernetes = kubernetes.prod }` explicitly to modules.

```hcl
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    }
  }
}
```

## Upgrading safely

1. Read the provider changelog for the target major and list removed/deprecated arguments.
2. Change the constraint in `versions.tf` only; run `terraform init -upgrade` in a branch.
3. Run `terraform validate` (or `node tools/validate.mjs`), then `terraform plan` against a non-production workspace.
4. Address deprecation warnings before they become errors, and commit the lock file with the constraint change.
5. Never combine a provider major upgrade with functional changes in the same pull request.

## Terraform CLI versions

CI pins Terraform itself (`TF_VERSION` in [.github/workflows/terraform.yml](../../.github/workflows/terraform.yml)). Locally, use a version manager (`tfenv`, `tfswitch`, `asdf`) and commit a `.terraform-version` file in real repositories so everyone runs the same CLI. Modules in this pack never rely on features newer than 1.5 unless their README says so.
