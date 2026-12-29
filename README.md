# terraform-libraries

A multi-provider Terraform template pack: small, secure-by-default modules for AWS, Azure, GCP, Kubernetes, Helm, Docker, Cloudflare, GitHub and Grafana, plus a provider-agnostic core, runnable example roots, and 63 end-to-end use cases that compose them.

**10 provider folders · 42 modules · 56 example roots · 63 use cases**

Everything in this repository is a static template. Nothing is applied by its authors, no state or credentials are included, and every value that would identify a real account, domain or secret is a placeholder (`<ACCOUNT_ID>`, `<PROJECT_ID>`, `example.com`, `00000000000000000000000000000000`, `203.0.113.10`).

## How the pieces fit

```mermaid
flowchart TB
  subgraph core["terraform-core"]
    chapters["docs/ chapters"]
    tags["modules/standard-tags"]
  end
  subgraph provider["Each provider folder (aws, azure, gcp, ...)"]
    modules["modules/&lt;name&gt; - versions, main, variables, outputs, README, tests/"]
    basic["modules/&lt;name&gt;/examples/basic"]
    roots["examples/&lt;name&gt; - runnable roots"]
  end
  subgraph recipes["use-cases/"]
    common["common C1.x - single capability"]
    mid["mid M1.x - small stack"]
    heavy["heavy H1.x - org baseline"]
  end
  chapters --> modules
  tags --> modules
  modules --> basic
  modules --> roots
  modules --> recipes
  roots --> recipes
```

- A **module** is the reusable unit: no provider or backend blocks, typed and validated variables, hardened defaults, a README and a minimal `examples/basic`.
- An **example root** is a complete configuration you copy and run: `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars.example` and a step-by-step README.
- A **use case** is a recipe that wires several modules together for one outcome, with architecture, code, verification and pitfalls in a fixed nine-section order.
- **Tests** (`tests/*.tftest.hcl`) exercise module validation and naming with `mock_provider`, so they run offline without credentials.

## Folder map

| Folder | Modules | Example roots | What it is for |
| --- | --- | --- | --- |
| [terraform-core/](terraform-core/README.md) | 1 | 6 | Language, state, workspace vs per-env, module design, version pinning, testing, CI chapters; provider-agnostic `standard-tags` module; five credential-free examples including a `terraform test` suite |
| [aws/](aws/README.md) | 9 | 10 | `vpc`, `s3-bucket`, `iam-role`, `security-group`, `ec2-baseline`, `alb`, `rds-postgres`, `state-backend`, `github-oidc-role` and the `web-app-stack` root (VPC + ALB + EC2 + RDS) |
| [azure/](azure/README.md) | 6 | 7 | `resource-group`, `virtual-network`, `storage-account`, `linux-vm`, `key-vault`, `log-analytics` and the `vm-stack` root |
| [gcp/](gcp/README.md) | 6 | 7 | `vpc-network`, `gcs-bucket`, `service-account`, `compute-instance`, `firewall-rules`, `cloud-sql` and the `private-vm-stack` root |
| [kubernetes/](kubernetes/README.md) | 4 | 5 | `namespace` (quota + limits), `rbac`, `network-policy`, `workload` and the `app-platform` root |
| [helm/](helm/README.md) | 3 | 4 | `release`, `ingress-nginx`, `cert-manager` and the `ingress-stack` root |
| [docker/](docker/README.md) | 3 | 4 | `network`, `container`, `image` and the `web-stack` root |
| [cloudflare/](cloudflare/README.md) | 4 | 5 | `dns-record`, `zone-tls`, `waf-ruleset`, `tunnel` and the `zone-hardening` root |
| [github/](github/README.md) | 3 | 4 | `repository`, `branch-protection`, `team` and the `repo-hardening` root |
| [grafana/](grafana/README.md) | 3 | 4 | `data-source`, `folder-dashboard`, `alerting` and the `observability-stack` root |
| [use-cases/](use-cases/README.md) | - | - | 63 recipes: 27 common, 19 mid, 17 heavy, each with the same nine sections |
| [tools/](tools/validate.mjs) | - | - | Stdlib-only validator (`validate.mjs`), Markdown link checker (`check-links.mjs`), Markdown lint (`lint-markdown.mjs`), static docs site generator (`build-site.mjs`), helper script (`apply-checks.sh`) |
| [.github/workflows/terraform.yml](.github/workflows/terraform.yml) | - | - | CI: static checks, link check, Markdown lint, gitleaks secret scan, `terraform fmt -check`, `terraform validate`, module `terraform test` suites, advisory TFLint |
| [.github/workflows/pages.yml](.github/workflows/pages.yml) | - | - | Builds the static documentation site from Markdown and deploys it to GitHub Pages on every push to `main` |

Each provider folder has its own `README.md`, a `backend.tf.example` remote-state template, `modules/<module>/` (with `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `README.md`, `examples/basic/` and, where the logic is worth testing, `tests/<name>.tftest.hcl`) and top-level `examples/<example>/`.

## What do I want to build? Which folder?

| I want to... | Go to |
| --- | --- |
| Learn Terraform state, modules, workspaces, testing or CI patterns | [terraform-core/docs/](terraform-core/README.md) and [terraform-core/examples/](terraform-core/README.md) |
| Create a VPC, subnet, NAT, security baseline or security groups on AWS | [aws/](aws/README.md) — [C1.2](use-cases/common/C1.2-vpc-public-private-subnets.md), [C1.4](use-cases/common/C1.4-ec2-instance-baseline.md), [C1.19](use-cases/common/C1.19-aws-security-group-baseline.md) |
| Put an ALB in front of my application on AWS | [aws/](aws/README.md) — [C1.20](use-cases/common/C1.20-aws-application-load-balancer.md), [M1.1](use-cases/mid/M1.1-aws-three-tier-web-app.md), [M1.17](use-cases/mid/M1.17-aws-alb-cloudflare-edge.md) |
| Create a private bucket, IAM role, RDS database or OIDC role on AWS | [aws/](aws/README.md) — [C1.1](use-cases/common/C1.1-private-s3-bucket.md), [C1.3](use-cases/common/C1.3-least-privilege-iam-role.md), [C1.5](use-cases/common/C1.5-managed-postgresql-rds.md), [M1.7](use-cases/mid/M1.7-github-actions-oidc-keyless-cicd.md) |
| Build a resource group, VNet, VM, storage account, Key Vault or Log Analytics workspace on Azure | [azure/](azure/README.md) — [C1.7](use-cases/common/C1.7-azure-resource-group-vnet-nsg.md), [C1.8](use-cases/common/C1.8-azure-storage-private-containers.md), [C1.18](use-cases/common/C1.18-azure-linux-vm-baseline.md), [C1.23](use-cases/common/C1.23-azure-log-analytics-workspace.md), [M1.14](use-cases/mid/M1.14-azure-key-vault-secrets.md), [H1.15](use-cases/heavy/H1.15-azure-multi-subscription-landing-zone.md) |
| Build a VPC, GCS bucket, private VM, Cloud SQL, firewall rules or least-privilege service account on GCP | [gcp/](gcp/README.md) — [C1.9](use-cases/common/C1.9-gcp-private-gcs-bucket.md), [C1.10](use-cases/common/C1.10-gcp-vpc-subnets-nat.md), [C1.22](use-cases/common/C1.22-gcp-firewall-rules.md), [C1.24](use-cases/common/C1.24-gcp-cloud-sql-private-ip.md), [M1.3](use-cases/mid/M1.3-gcp-private-vm-stack.md), [M1.16](use-cases/mid/M1.16-gcp-least-privilege-service-accounts.md), [M1.19](use-cases/mid/M1.19-gcp-web-stack-cloud-sql.md), [H1.16](use-cases/heavy/H1.16-gcp-organization-landing-zone.md) |
| Give a team a namespace, quota, RBAC, network policies and a workload on Kubernetes | [kubernetes/](kubernetes/README.md) — [C1.11](use-cases/common/C1.11-kubernetes-namespace-rbac.md), [C1.21](use-cases/common/C1.21-kubernetes-network-policy.md), [C1.26](use-cases/common/C1.26-kubernetes-workload-service.md), [M1.4](use-cases/mid/M1.4-kubernetes-app-platform.md), [M1.18](use-cases/mid/M1.18-kubernetes-ingress-tls-app.md), [H1.12](use-cases/heavy/H1.12-kubernetes-fleet-baseline.md) |
| Install ingress-nginx or cert-manager with Helm | [helm/](helm/README.md) — [C1.12](use-cases/common/C1.12-helm-release.md), [M1.5](use-cases/mid/M1.5-helm-ingress-and-certificates.md) |
| Run containers on a local Docker host or build an image with Terraform | [docker/](docker/README.md) — [C1.13](use-cases/common/C1.13-docker-network-container.md), [C1.25](use-cases/common/C1.25-docker-build-image.md), [M1.6](use-cases/mid/M1.6-docker-web-cache-stack.md) |
| Manage DNS, TLS, WAF or publish a private origin through Cloudflare | [cloudflare/](cloudflare/README.md) — [C1.14](use-cases/common/C1.14-cloudflare-dns-tls.md), [C1.27](use-cases/common/C1.27-cloudflare-waf-custom-rules.md), [M1.9](use-cases/mid/M1.9-cloudflare-edge-hardening.md), [M1.15](use-cases/mid/M1.15-cloudflare-tunnel-private-origins.md), [H1.14](use-cases/heavy/H1.14-multi-zone-edge-baseline.md) |
| Harden GitHub repositories, branches and teams, or federate CI to AWS, GCP and Azure | [github/](github/README.md) — [C1.15](use-cases/common/C1.15-github-repo-hardening.md), [M1.8](use-cases/mid/M1.8-github-org-guardrails.md), [M1.7](use-cases/mid/M1.7-github-actions-oidc-keyless-cicd.md), [H1.17](use-cases/heavy/H1.17-multi-cloud-oidc-federation.md) |
| Manage Grafana data sources, dashboards and alerts as code | [grafana/](grafana/README.md) — [C1.16](use-cases/common/C1.16-grafana-datasource-dashboard.md), [M1.10](use-cases/mid/M1.10-grafana-observability-as-code.md), [H1.13](use-cases/heavy/H1.13-observability-platform-as-code.md) |
| Bootstrap remote state before anything else | [C1.6](use-cases/common/C1.6-remote-state-backend-bootstrap.md) and each provider's `backend.tf.example` |
| Write tests for a module without cloud credentials | [terraform-core/docs/06-testing.md](terraform-core/docs/06-testing.md) and the `tests/*.tftest.hcl` files inside `aws/modules/s3-bucket`, `aws/modules/security-group`, `aws/modules/alb`, `aws/modules/iam-role`, `gcp/modules/gcs-bucket`, `gcp/modules/firewall-rules`, `azure/modules/log-analytics`, `kubernetes/modules/namespace`, `kubernetes/modules/network-policy` and `cloudflare/modules/dns-record` |
| Standardise an organisation: accounts, landing zones, CI drift detection, policy, cost, DR | [use-cases/heavy/](use-cases/README.md) — [H1.1](use-cases/heavy/H1.1-aws-multi-account-organization-baseline.md) onward, including [H1.15](use-cases/heavy/H1.15-azure-multi-subscription-landing-zone.md), [H1.16](use-cases/heavy/H1.16-gcp-organization-landing-zone.md) and [H1.17](use-cases/heavy/H1.17-multi-cloud-oidc-federation.md) |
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
| `node tools/validate.mjs` | Static checks plus `terraform fmt -check`, `terraform init -backend=false && terraform validate` for every root and `terraform test` for every root with a `tests/` directory | Yes; prints a clear `SKIPPED` notice for the Terraform part when the binary is absent |
| `node tools/check-links.mjs` | Verifies every relative Markdown link and anchor target resolves inside the repository | No |
| `node tools/lint-markdown.mjs` | Markdown hygiene: tabs, trailing whitespace, consecutive blank lines, missing fence languages, trailing newline | No |
| `node tools/build-site.mjs` | Builds the static documentation site into `site/` (Markdown to HTML, rewrites relative links, checks internal hrefs); `--out <dir>` overrides the output directory | No |
| `tools/apply-checks.sh` | Convenience wrapper that runs the checks with sensible fallbacks | No |
| `make check` / `make links` / `make markdown` | Static validator, link checker and Markdown lint | No |
| `make site` | Builds the static documentation site into `site/` | No |
| `make fmt` / `make validate` | `terraform fmt -recursive` / init + validate every root | Yes |
| `make test` | Full validator (`tools/validate.mjs`) | Yes (skips cleanly otherwise) |
| `make lint` | `tflint --recursive` when `tflint` is on PATH, otherwise prints `SKIPPED` | Yes, optional |

The same checks run in [.github/workflows/terraform.yml](.github/workflows/terraform.yml), and [.github/workflows/pages.yml](.github/workflows/pages.yml) publishes the generated site to GitHub Pages on every push to `main`. All commands are read-only with respect to cloud APIs: `terraform validate` runs with `-backend=false`, `terraform test` uses mocked providers, and nothing plans or applies against a real environment.

## Conventions

- **Tagging**: every resource that supports tags receives the standard map from `terraform-core/modules/standard-tags` - `project`, `environment`, and `managed_by = "terraform"`, plus optional `owner`, `cost_center` and free-form `extra_tags` merged last. GCP modules use the equivalent `labels` map.
- **Naming**: resource names are derived from `name_prefix` and `environment` (`<name_prefix>-<environment>-<suffix>`), lowercase, hyphenated, and validated by regex in each module's `variables.tf`.
- **Versions**: every module and example has a `versions.tf` with `required_version = ">= 1.5"` and a pessimistic (`~>`) provider constraint. Provider pins: `hashicorp/aws ~> 6.0`, `hashicorp/azurerm ~> 4.0`, `hashicorp/google ~> 6.0`, `hashicorp/kubernetes ~> 2.0`, `hashicorp/helm ~> 2.0`, `kreuzwerker/docker ~> 3.0`, `cloudflare/cloudflare ~> 4.0`, `integrations/github ~> 6.0`, `grafana/grafana ~> 3.0`.
- **Variables**: every input has an explicit `type`, a non-empty `description`, a safe `default` when one is sensible (required inputs have no default), `validation` blocks for real constraints (enums, regex, ranges, ARN shapes) and `sensitive = true` for credentials, tokens and secrets.
- **Secure by default**: private buckets and storage accounts, encrypted storage, no public IPs unless a variable explicitly enables them, TLS-only policies where the provider supports them, least-privilege roles, default-deny network policies, local authentication disabled on Log Analytics, deletion protection and final snapshots on stateful resources.
- **State**: modules never contain `backend` or `provider` blocks. Roots that need remote state copy the provider's `backend.tf.example` to `backend.tf` and fill placeholder values. `.terraform.lock.hcl` is intentionally ignored in this template pack (each example resolves the newest provider allowed by its `~>` constraint on first `init`); when you adopt an example as a real root, stop ignoring the lock file and commit it so upgrades are deliberate. `terraform.tfvars` is ignored; `*.tfvars.example` files are kept and contain only placeholders (`changeme`, `example.com`), never usable credentials.
- **Documentation**: plain Markdown, relative links only, no external images or badges. Module READMEs have a one-line purpose, "What it creates", Inputs, Outputs, a usage snippet, a cost/cleanup note and a link to their example. Use cases follow a fixed nine-section order.
- **No stubs**: no `TODO`, `FIXME` or `TBD` markers; the validator rejects them.

## Verification and caveats

Checks that ran while this pack was built (all offline, no cloud account contacted):

- `tools/validate.mjs` static checks: 10 provider folders, 42 modules, 56 example roots (module `examples/basic` plus provider-level examples), 63 use cases indexed, zero errors and zero warnings.
- `tools/validate.mjs` full run with Terraform 1.17.3: `terraform fmt -check -recursive` clean, 98/98 roots passed `terraform init -backend=false` + `terraform validate`, and 11/11 `terraform test` suites passed (54 run blocks).
- `tools/check-links.mjs`: every relative link in every Markdown file resolves to an existing file (zero broken links).
- `tools/lint-markdown.mjs`: every Markdown file passes the hygiene checks.
- `tools/build-site.mjs`: all Markdown pages are generated and every internal link in the generated site resolves.
- `terraform test` suites use `mock_provider` and `command = plan` (plus `expect_failures` for rejected inputs), so they need no credentials and create nothing.
- `gitleaks 8.30.1` (`gitleaks detect --no-git --redact`): no leaks found.

Checks that did **not** run, by design or by environment:

- **No live applies, imports or cloud API calls** of any kind. No resource in this repository was created, read or modified in a real AWS, Azure, GCP, Kubernetes, Cloudflare, GitHub, Grafana or Docker environment. `terraform validate` proves configuration and provider schema consistency, not that your account quotas, permissions or region availability allow the apply.
- **No `tflint`**: the binary was not installed in the build environment; the Makefile and CI treat it as advisory and skip it with a notice when absent.
- **No conftest/OPA binary**: the Rego policy snippets in use cases are illustrative and were not evaluated by a policy engine here.
- **Provider-version assumptions**: validation ran against the newest provider versions matching the `~>` constraints at build time (Terraform 1.17.3): aws 6.75.0, azurerm 4.81.0, google 6.50.0, kubernetes 2.38.0, helm 2.17.0, kreuzwerker/docker 3.9.0, cloudflare 4.52.12, integrations/github 6.13.0, grafana 3.25.9. Resources and arguments used are documented stable in those major versions; where an argument is version-sensitive (for example `json_data_encoded` and `grafana_rule_group` in Grafana provider 3.x, the `features { key_vault {} }` block required by azurerm 4.x, v6 GitHub provider repository settings, `local_authentication_enabled` on azurerm 4.x Log Analytics), the module README says so.
- **Placeholders in tfvars examples**: values like `changeme` are rejected by module `validation` blocks on purpose; the example READMEs tell you to replace them before planning.

## Documentation index

- [terraform-core/README.md](terraform-core/README.md) - language, state, module design, pinning, testing and CI chapters; `standard-tags` module and five examples.
- [use-cases/README.md](use-cases/README.md) - tier table, full 63-file index, how to run a use case, provider coverage map.
- Provider guides: [aws](aws/README.md), [azure](azure/README.md), [gcp](gcp/README.md), [kubernetes](kubernetes/README.md), [helm](helm/README.md), [docker](docker/README.md), [cloudflare](cloudflare/README.md), [github](github/README.md), [grafana](grafana/README.md).
- Core chapters: [01 - Language fundamentals](terraform-core/docs/01-language-fundamentals.md), [02 - State and backends](terraform-core/docs/02-state-and-backends.md), [03 - Workspaces vs per-env](terraform-core/docs/03-workspaces-vs-per-env.md), [04 - Module design](terraform-core/docs/04-module-design.md), [05 - Provider and version pinning](terraform-core/docs/05-provider-and-version-pinning.md), [06 - Testing](terraform-core/docs/06-testing.md), [07 - CI patterns](terraform-core/docs/07-ci-patterns.md).
- Project files: [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), [CHANGELOG.md](CHANGELOG.md), [LICENSE](LICENSE) - MIT, Copyright (c) 2026 Andre Kurnia.
- Published site: the [pages workflow](.github/workflows/pages.yml) deploys the generated HTML version of this documentation to GitHub Pages; run `make site` to build it locally into `site/`.
