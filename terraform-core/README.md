# Terraform Core

Everything in this folder is about Terraform itself: language fundamentals, state and backends, environment strategies, module design, version pinning, testing and CI. It ships one provider-agnostic module and five runnable examples that need no cloud account.

## Documentation

| Chapter | What you learn |
|---|---|
| [01 - Language fundamentals](docs/01-language-fundamentals.md) | Variables, validation, locals, types, `for_each`, `dynamic`, lifecycle, `check`, `moved` and `import`. |
| [02 - State and backends](docs/02-state-and-backends.md) | What state holds, remote backends (S3, Azure, GCS), locking, encryption and partial configuration. |
| [03 - Workspaces vs per-env directories](docs/03-workspaces-vs-per-env.md) | Trade-offs and a decision guide. |
| [04 - Module design](docs/04-module-design.md) | Boundaries, input/output contracts, composition and conventions used across this pack. |
| [05 - Provider and version pinning](docs/05-provider-and-version-pinning.md) | `required_version`, `~>` constraints, lock files, upgrade workflow. |
| [06 - Testing](docs/06-testing.md) | `terraform validate`, native `terraform test`, when to reach for Terratest. |
| [07 - CI patterns](docs/07-ci-patterns.md) | fmt, validate, test, plan and apply pipelines with OIDC and approvals. |

## Modules

| Module | Purpose | Version constraint |
|---|---|---|
| [standard-tags](modules/standard-tags/README.md) | Normalises `project`, `environment`, `managed_by` tags and derives a lowercase name prefix. | Terraform `>= 1.5`, no providers |

## Examples

| Example | Demonstrates |
|---|---|
| [local-module](examples/local-module/README.md) | First root module: variables with validation, locals, a local child module, `for_each`, outputs. |
| [per-env-dev](examples/per-env-dev/README.md) / [per-env-prod](examples/per-env-prod/README.md) | One root directory per environment sharing the same module. |
| [workspaces](examples/workspaces/README.md) | One root, environment selected with `terraform.workspace`. |
| [testing](examples/testing/README.md) | Native `terraform test` suite with `command = plan` and `expect_failures`. |

## Backend template

[backend.tf.example](backend.tf.example) shows commented remote state blocks for S3, Azure Storage and GCS. Copy it to `backend.tf`, uncomment the block you need, and pass environment-specific values with `-backend-config` or partial configuration.

## Before you apply

1. Run the examples from their own directory after `terraform init`; they use local state by default.
2. Never commit `terraform.tfstate` or `*.tfvars`; both are listed in the root `.gitignore`.
3. When you adopt a shared module, pin it by Git tag or registry version instead of a relative path (see [04 - Module design](docs/04-module-design.md)).

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `Unsupported Terraform Core version` | Terraform older than 1.5 | Install Terraform 1.5 or newer (CI uses 1.17.3). |
| `Invalid value for variable "environment"` | Value not in `dev`, `staging`, `prod` | Use one of the three values declared in the validation block. |
| `terraform test` cannot find tests | Tests must live in `tests/*.tftest.hcl` next to the root module | Run `terraform test` from the root module directory. |
| `Error acquiring the state lock` | Interrupted run or concurrent apply | Confirm no other run is active, then `terraform force-unlock <LOCK_ID>`. |

## Extending

- Add a new provider-agnostic helper as `modules/<name>/` with `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `README.md` and `examples/basic/`, then run `node tools/validate.mjs --static-only`.
- New chapters follow the same naming pattern `docs/NN-topic.md` and are linked from the table above.
- Provider-specific guides continue in the sibling folders: [aws](../aws/README.md), [azure](../azure/README.md), [gcp](../gcp/README.md), [kubernetes](../kubernetes/README.md), [helm](../helm/README.md), [docker](../docker/README.md), [cloudflare](../cloudflare/README.md), [github](../github/README.md), [grafana](../grafana/README.md).
