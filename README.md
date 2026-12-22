# terraform-libraries

A multi-provider Terraform template pack: small, secure-by-default modules for AWS, Azure, GCP, Kubernetes, Helm, Docker, Cloudflare, GitHub and Grafana, plus a provider-agnostic core, runnable example roots, and 48 end-to-end use cases that compose them.

**10 provider folders · 37 modules · 51 example roots · 48 use cases**

Everything in this repository is a static template. Nothing is applied by its authors, no state or credentials are included, and every value that would identify a real account, domain or secret is a placeholder (`<ACCOUNT_ID>`, `<PROJECT_ID>`, `example.com`, `00000000000000000000000000000000`, `203.0.113.10`).

## Folder map

| Folder | Modules | Example roots | What it is for |
| --- | --- | --- | --- |
| [terraform-core/](terraform-core/README.md) | 1 | 6 | Language, state, workspace vs per-env, module design, version pinning, testing, CI chapters; provider-agnostic `standard-tags` module; five credential-free examples including a `terraform test` suite |
| [aws/](aws/README.md) | 7 | 8 | `vpc`, `s3-bucket`, `iam-role`, `ec2-baseline`, `rds-postgres`, `state-backend`, `github-oidc-role` and the `web-app-stack` root |
| [azure/](azure/README.md) | 5 | 6 | `resource-group`, `virtual-network`, `storage-account`, `linux-vm`, `key-vault` and the `vm-stack` root |
| [gcp/](gcp/README.md) | 5 | 6 | `vpc-network`, `gcs-bucket`, `service-account`, `compute-instance`, `cloud-sql` and the `private-vm-stack` root |
| [kubernetes/](kubernetes/README.md) | 3 | 4 | `namespace` (quota + limits), `rbac`, `workload` and the `app-platform` root |
| [helm/](helm/README.md) | 3 | 4 | `release`, `ingress-nginx`, `cert-manager` and the `ingress-stack` root |
| [docker/](docker/README.md) | 3 | 4 | `network`, `container`, `image` and the `web-stack` root |
| [cloudflare/](cloudflare/README.md) | 4 | 5 | `dns-record`, `zone-tls`, `waf-ruleset`, `tunnel` and the `zone-hardening` root |
| [github/](github/README.md) | 3 | 4 | `repository`, `branch-protection`, `team` and the `repo-hardening` root |
| [grafana/](grafana/README.md) | 3 | 4 | `data-source`, `folder-dashboard`, `alerting` and the `observability-stack` root |
| [use-cases/](use-cases/README.md) | - | - | 48 recipes: 18 common, 16 mid, 14 heavy, each with the same nine sections |
| [tools/](tools/validate.mjs) | - | - | Stdlib-only validator (`validate.mjs`), Markdown link checker (`check-links.mjs`), helper script (`apply-checks.sh`) |
| [.github/workflows/terraform.yml](.github/workflows/terraform.yml) | - | - | CI: static checks, link check, `terraform fmt -check`, `terraform validate`, `terraform test`, advisory TFLint |

Each provider folder has its own `README.md`, a `backend.tf.example` remote-state template, `modules/<module>/` (with `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `README.md`, `examples/basic/`) and top-level `examples/<example>/`.

## What do I want to build? Which folder?

| I want to... | Go to |
| --- | --- |
| Learn Terraform state, modules, workspaces, testing or CI patterns | [terraform-core/docs/](terraform-core/README.md) and [terraform-core/examples/](terraform-core/README.md) |
| Create a VPC, subnet, NAT, security baseline on AWS | [aws/](aws/README.md) — [C1.2](use-cases/common/C1.2-vpc-public-private-subnets.md), [C1.4](use-cases/common/C1.4-ec2-instance-baseline.md) |
| Create a private bucket, IAM role, RDS database or OIDC role on AWS | [aws/](aws/README.md) — [C1.1](use-cases/common/C1.1-private-s3-bucket.md), [C1.3](use-cases/common/C1.3-least-privilege-iam-role.md), [C1.5](use-cases/common/C1.5-managed-postgresql-rds.md), [M1.7](use-cases/mid/M1.7-github-actions-oidc-keyless-cicd.md) |
| Build a resource group, VNet, VM, storage account or Key Vault on Azure | [azure/](azure/README.md) — [C1.7](use-cases/common/C1.7-azure-resource-group-vnet-nsg.md), [C1.8](use-cases/common/C1.8-azure-storage-private-containers.md), [C1.18](use-cases/common/C1.18-azure-linux-vm-baseline.md), [M1.14](use-cases/mid/M1.14-azure-key-vault-secrets.md) |
| Build a VPC, GCS bucket, private VM, Cloud SQL or least-privilege service account on GCP | [gcp/](gcp/README.md) — [C1.9](use-cases/common/C1.9-gcp-private-gcs-bucket.md), [C1.10](use-cases/common/C1.10-gcp-vpc-subnets-nat.md), [M1.3](use-cases/mid/M1.3-gcp-private-vm-stack.md), [M1.16](use-cases/mid/M1.16-gcp-least-privilege-service-accounts.md) |
| Give a team a namespace, quota, RBAC and a workload on Kubernetes | [kubernetes/](kubernetes/README.md) — [C1.11](use-cases/common/C1.11-kubernetes-namespace-rbac.md), [M1.4](use-cases/mid/M1.4-kubernetes-app-platform.md), [H1.12](use-cases/heavy/H1.12-kubernetes-fleet-baseline.md) |
| Install ingress-nginx or cert-manager with Helm | [helm/](helm/README.md) — [C1.12](use-cases/common/C1.12-helm-release.md), [M1.5](use-cases/mid/M1.5-helm-ingress-and-certificates.md) |
| Run containers on a local Docker host | [docker/](docker/README.md) — [C1.13](use-cases/common/C1.13-docker-network-container.md), [M1.6](use-cases/mid/M1.6-docker-web-cache-stack.md) |
| Manage DNS, TLS, WAF or publish a private origin through Cloudflare | [cloudflare/](cloudflare/README.md) — [C1.14](use-cases/common/C1.14-cloudflare-dns-tls.md), [M1.9](use-cases/mid/M1.9-cloudflare-edge-hardening.md), [M1.15](use-cases/mid/M1.15-cloudflare-tunnel-private-origins.md), [H1.14](use-cases/heavy/H1.14-multi-zone-edge-baseline.md) |
| Harden GitHub repositories, branches and teams | [github/](github/README.md) — [C1.15](use-cases/common/C1.15-github-repo-hardening.md), [M1.8](use-cases/mid/M1.8-github-org-guardrails.md) |
| Manage Grafana data sources, dashboards and alerts as code | [grafana/](grafana/README.md) — [C1.16](use-cases/common/C1.16-grafana-datasource-dashboard.md), [M1.10](use-cases/mid/M1.10-grafana-observability-as-code.md), [H1.13](use-cases/heavy/H1.13-observability-platform-as-code.md) |
| Bootstrap remote state before anything else | [C1.6](use-cases/common/C1.6-remote-state-backend-bootstrap.md) and each provider's `backend.tf.example` |
| Standardise an organisation: accounts, CI drift detection, policy, cost, DR | [use-cases/heavy/](use-cases/README.md) — [H1.1](use-cases/heavy/H1.1-aws-multi-account-organization-baseline.md) onward |
| See every recipe with its ID, focus and provider | [use-cases/README.md](use-cases/README.md) |

## Quick start

Pick the example closest to your goal and run it from its own directory. Every example ships `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars.example` and a `README.md` with init, plan, apply, verify and destroy steps.

```bash
# 1. A credential-free example (no cloud account needed)
cd terraform-core/examples/local-module
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
terraform destroy

# 2. A cloud example (AWS shown; see each provider README for auth)
cd aws/modules/s3-bucket/examples/basic
cp terraform.tfvars.example terraform.tfvars
export AWS_PROFILE="<profile>"
terraform init
terraform plan
terraform apply
```

Requirements: Terraform `>= 1.5` (CI and this pack's verification used 1.17.3). Node is only needed for the optional repository tooling, not for Terraform itself.

## Tooling

All scripts use only the Node.js (>= 20) or Python 3 standard library - no `npm install`, no `pip install`.

| Command | What it does | Needs Terraform binary? |
| --- | --- | --- |
| `node tools/validate.mjs --static-only` | Structure, naming, README/variable/output coverage, tfvars keys, forbidden placeholder markers, cross-references | No |
| `node tools/validate.mjs` | Static checks plus `terraform fmt -check` and `terraform init -backend=false && terraform validate` for every root | Yes; prints a clear `SKIPPED` notice for the Terraform part when the binary is absent |
| `node tools/check-links.mjs` | Verifies every relative Markdown link and anchor target resolves inside the repository | No |
| `tools/apply-checks.sh` | Convenience wrapper that runs the checks with sensible fallbacks | No |
| `make check` / `make links` | Static validator and link checker | No |
| `make fmt` / `make validate` | `terraform fmt -recursive` / init + validate every root | Yes |
| `make test` | Full validator (`tools/validate.mjs`) | Yes (skips cleanly otherwise) |
| `make lint` | `tflint --recursive` when `tflint` is on PATH, otherwise prints `SKIPPED` | Yes, optional |

The same checks run in [.github/workflows/terraform.yml](.github/workflows/terraform.yml). All commands are read-only with respect to cloud APIs: `terraform validate` runs with `-backend=false` and never plans or applies.

## Conventions

- **Tagging**: every resource that supports tags receives the standard map from `terraform-core/modules/standard-tags` - `project`, `environment`, and `managed_by = "terraform"`, plus optional `owner`, `cost_center` and free-form `extra_tags` merged last. GCP modules use the equivalent `labels` map.
- **Naming**: resource names are derived from `name_prefix` and `environment` (`<name_prefix>-<environment>-<suffix>`), lowercase, hyphenated, and validated by regex in each module's `variables.tf`.
- **Versions**: every module and example has a `versions.tf` with `required_version = ">= 1.5"` and a pessimistic (`~>`) provider constraint. Provider pins: `hashicorp/aws ~> 6.0`, `hashicorp/azurerm ~> 4.0`, `hashicorp/google ~> 6.0`, `hashicorp/kubernetes ~> 2.0`, `hashicorp/helm ~> 2.0`, `kreuzwerker/docker ~> 3.0`, `cloudflare/cloudflare ~> 4.0`, `integrations/github ~> 6.0`, `grafana/grafana ~> 3.0`.
- **Variables**: every input has an explicit `type`, a non-empty `description`, a safe `default` when one is sensible (required inputs have no default), `validation` blocks for real constraints (enums, regex, ranges, ARN shapes) and `sensitive = true` for credentials, tokens and secrets.
- **Secure by default**: private buckets and storage accounts, encrypted storage, no public IPs unless a variable explicitly enables them, TLS-only policies where the provider supports them, least-privilege roles, deletion protection and final snapshots on stateful resources.
- **State**: modules never contain `backend` or `provider` blocks. Roots that need remote state copy the provider's `backend.tf.example` to `backend.tf` and fill placeholder values. `.terraform.lock.hcl` is intentionally ignored in this template pack (each example resolves the newest provider allowed by its `~>` constraint on first `init`); when you adopt an example as a real root, stop ignoring the lock file and commit it so upgrades are deliberate. `terraform.tfvars` is ignored; `*.tfvars.example` files are kept and contain only placeholders (`changeme`, `example.com`), never usable credentials.
- **Documentation**: plain Markdown, relative links only, no external images or badges. Module READMEs have a one-line purpose, "What it creates", Inputs, Outputs, a usage snippet, a cost/cleanup note and a link to their example. Use cases follow a fixed nine-section order.
- **No stubs**: no `TODO`, `FIXME` or `TBD` markers; the validator rejects them.

## Verification and caveats

Checks that ran while this pack was built (all offline, no cloud account contacted):

- `tools/validate.mjs` static checks: 10 provider folders, 37 modules, 51 example roots, 48 use cases indexed, zero errors and zero warnings.
- `tools/check-links.mjs`: every relative link in every Markdown file resolves to an existing file (zero broken links).
- `terraform fmt -check -recursive` (clean) and `terraform init -backend=false` + `terraform validate` with Terraform 1.17.3: 88/88 roots passed (every module example, provider example and terraform-core example).
- `terraform test` on `terraform-core/examples/testing`: `Success! 3 passed, 0 failed.` (the `terraform-core` examples use only built-in `terraform_data`, so they need no provider; they were validated offline and were not planned against state).

Checks that did **not** run, by design or by environment:

- **No live applies, imports or cloud API calls** of any kind. No resource in this repository was created, read or modified in a real AWS, Azure, GCP, Kubernetes, Cloudflare, GitHub, Grafana or Docker environment. `terraform validate` proves configuration and provider schema consistency, not that your account quotas, permissions or region availability allow the apply.
- **No `tflint`**: the binary was not installed in the build environment; the Makefile and CI treat it as advisory and skip it with a notice when absent.
- **No conftest/OPA binary**: the Rego policy snippets in use cases are illustrative and were not evaluated by a policy engine here.
- **Provider-version assumptions**: validation ran against the newest provider versions matching the `~>` constraints at build time (Terraform 1.17.3): aws 6.75.0, azurerm 4.81.0, google 6.50.0, kubernetes 2.38.0, helm 2.17.0, kreuzwerker/docker 3.9.0, cloudflare 4.52.12, integrations/github 6.13.0, grafana 3.25.9. Resources and arguments used are documented stable in those major versions; where an argument is version-sensitive (for example `json_data_encoded` and `grafana_rule_group` in Grafana provider 3.x, the `features { key_vault {} }` block required by azurerm 4.x, v6 GitHub provider repository settings), the module README says so.
- **Placeholders in tfvars examples**: values like `changeme` are rejected by module `validation` blocks on purpose; the example READMEs tell you to replace them before planning.

## Documentation index

- [terraform-core/README.md](terraform-core/README.md) - language, state, module design, pinning, testing and CI chapters; `standard-tags` module and five examples.
- [use-cases/README.md](use-cases/README.md) - tier table, full 48-file index, how to run a use case, provider coverage map.
- Provider guides: [aws](aws/README.md), [azure](azure/README.md), [gcp](gcp/README.md), [kubernetes](kubernetes/README.md), [helm](helm/README.md), [docker](docker/README.md), [cloudflare](cloudflare/README.md), [github](github/README.md), [grafana](grafana/README.md).
- Core chapters: [01 - Language fundamentals](terraform-core/docs/01-language-fundamentals.md), [02 - State and backends](terraform-core/docs/02-state-and-backends.md), [03 - Workspaces vs per-env](terraform-core/docs/03-workspaces-vs-per-env.md), [04 - Module design](terraform-core/docs/04-module-design.md), [05 - Provider and version pinning](terraform-core/docs/05-provider-and-version-pinning.md), [06 - Testing](terraform-core/docs/06-testing.md), [07 - CI patterns](terraform-core/docs/07-ci-patterns.md).
- [LICENSE](LICENSE) - MIT, Copyright (c) 2026 Andre Kurnia.
