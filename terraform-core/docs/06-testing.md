# 06 - Testing

Terraform offers four layers of checks, cheapest first. Use all of them; each catches a different class of mistake.

## 1. `terraform fmt` and `terraform validate`

- `terraform fmt -check -recursive -diff` enforces canonical formatting. It needs no credentials.
- `terraform init -backend=false` followed by `terraform validate` checks syntax, types, attribute names and variable validation without contacting any cloud API or backend.
- The validator in [tools/validate.mjs](../../tools/validate.mjs) runs both for every module and example when a `terraform` binary exists, and prints a clear SKIPPED notice when it does not.

## 2. Native `terraform test`

Terraform 1.6+ (this pack requires 1.5+ and CI uses 1.17.3) supports `.tftest.hcl` files:

```text
<root-module>/
  main.tf ...
  tests/
    standard_tags.tftest.hcl
```

A test file contains `variables` blocks and one or more `run` blocks:

```hcl
variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "demo-app"
}

run "standard_tags_are_merged" {
  command = plan

  assert {
    condition     = output.tags["managed_by"] == "terraform"
    error_message = "managed_by must be set."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "creates_resources" {
  command = apply

  assert {
    condition     = output.label.name == "demo-app-dev"
    error_message = "label name must be derived from name_prefix and environment."
  }
}
```

Key points:

- `command = plan` runs the plan engine only: fast, offline, no cloud resources. Prefer it for assertions on computed values and validation.
- `command = apply` runs against real providers unless you use `mock_provider` (Terraform 1.7+), which replaces a provider with generated fake data so apply-mode tests stay offline.
- `variables` at file level apply to all runs; a `run`-level `variables` block overrides them for that run.
- `expect_failures = [var.environment]` asserts that a validation or precondition rejects bad input.
- Run with `terraform init && terraform test` (the root must be initialised; `-backend=false` is not needed because tests use a local test state directory).

The runnable example is [../examples/testing](../examples/testing/README.md). It has three passing runs and needs no provider.

## 3. Policy-as-code static analysis

Run in CI alongside tests:

- `tflint` with the bundled `terraform` ruleset (see `.tflint.hcl`) catches deprecated syntax, unused declarations and provider-specific pitfalls.
- `trivy config .` scans Terraform for insecure defaults (public buckets, open security groups).
- `checkov -d .` covers CIS benchmarks with hundreds of Terraform policies.

These tools are optional locally; the Makefile target `make lint` prints SKIPPED when `tflint` is missing. CI runs TFLint as an advisory job. See [H1.6 policy as code and terraform test](../../use-cases/heavy/H1.6-policy-as-code-and-terraform-test.md).

## 4. Integration tests (Terratest and friends)

For cases where the provider schema is not enough (a bucket really blocks public access, a cluster really runs a workload), use Go Terratest or Python `pytest` + `python-terraform` against a disposable account:

- Apply into a throwaway account/namespace with a unique `name_prefix`.
- Assert with the cloud SDK, not only with Terraform outputs.
- Always `defer` destroy and give the test a TTL.
- Never run integration tests against production credentials, and never in pull requests from forks.

## What this repository verifies

| Check | Runs when | Verified here |
|---|---|---|
| Static validator rules (structure, variables, outputs, secrets, naming) | always (Node 20+) | yes |
| Markdown link checker | always (Node 20+) | yes |
| `terraform fmt -check -recursive` | `terraform` binary on PATH | yes, with Terraform 1.17.3 |
| `terraform init -backend=false` + `validate` per module/example | `terraform` binary on PATH | yes, with Terraform 1.17.3 |
| `terraform test` in `terraform-core/examples/testing` | `terraform` binary on PATH | yes, with Terraform 1.17.3 |
| TFLint | `tflint` installed | no (not installed in the build environment) |
| `terraform plan` / `apply` against real clouds | human with credentials | never in this pack |
