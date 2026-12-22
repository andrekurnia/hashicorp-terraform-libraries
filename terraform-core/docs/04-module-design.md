# 04 - Module design

A module is a contract: inputs in, resources created, outputs out. The modules in this pack follow one shape so they can be dropped into any root with the same mental model.

## Anatomy

```text
modules/<name>/
  versions.tf      # required_version + required_providers with ~> constraints
  variables.tf     # every input: type, description, validation, safe defaults only
  main.tf          # resources, locals for names and tags
  outputs.tf       # identifiers and facts callers compose with
  README.md        # What it creates, Inputs, Outputs, usage, cost, example link
  examples/basic/  # runnable root module that calls this module and exercises every output
```

Rules every module in this pack keeps:

1. **No `provider` blocks inside modules.** The caller configures providers and credentials. This keeps modules reusable across regions, accounts and provider aliases.
2. **No hardcoded names.** Names and prefixes derive from `name_prefix`, which callers choose; examples pick globally unique values when a provider requires it.
3. **One tag/label map.** `merge({ project, environment, managed_by = "terraform" }, var.tags)`; the caller can override with `tags`. [../modules/standard-tags](../modules/standard-tags/README.md) packages the same convention for provider-agnostic use.
4. **Secure defaults.** Encryption on, public access blocked, private networking by default, least-privilege IAM. Turning a protection off requires an explicit input with a documented reason.
5. **Inputs are validated.** Real constraints live in `validation` blocks; secrets are `sensitive = true` and have no default.
6. **Outputs are stable and documented.** Prefer IDs, ARNs and names over whole resource objects.
7. **Provider pins state a minimum.** `versions.tf` pins with `~>`; the README names the minimum provider version when arguments are version-sensitive.
8. **No `null_resource` / `local-exec` / `remote-exec`.** If a task truly needs one, the reason is documented in the code and README. This pack currently needs none.

## Composition over configuration flags

Keep modules focused on one resource family (a bucket, a network, a role). Compose them in examples and use cases instead of adding a `create_network = true` flag to an application module. Compare:

- Bad: one `web-app` module with 60 variables that creates VPC, IAM, EC2 and RDS.
- Good: `vpc` + `ec2-baseline` + `rds-postgres` modules composed in [aws/examples/web-app-stack](../../aws/examples/web-app-stack/README.md).

When a module wraps another (for example a Helm release wrapper), expose only the inputs the wrapper needs and pass the rest through `values`.

## Calling modules: `for_each` at the call site

Instantiate a module many times with `for_each` rather than building lists into one module:

```hcl
module "bucket" {
  source   = "../../modules/s3-bucket"
  for_each = var.buckets

  name_prefix   = each.key
  project       = var.project
  environment   = var.environment
  bucket_suffix = each.value.suffix
  tags          = each.value.tags
}
```

See [M1.12 composing modules with for_each](../../use-cases/mid/M1.12-for-each-many-of-a-kind.md) for a complete example.

## Versioning and distribution

- While a module lives in the same repository as its root, use a local relative source (`source = "../../modules/s3-bucket"`).
- When modules are shared across repositories, publish them to a registry or a Git repository and pin: `source = "git::https://github.com/<ORG>/terraform-modules.git//aws/s3-bucket?ref=v1.3.0"`.
- Follow semantic versioning on the module contract: breaking input/output removal or rename is a major bump; new optional inputs are minor; fixes are patch.
- [H1.7 internal module registry and semantic versioning](../../use-cases/heavy/H1.7-internal-module-registry-semver.md) describes release automation.

## Testing a module

Each module ships `examples/basic`, which is the fixture for `terraform init -backend=false && terraform validate` in CI and a template for `terraform test`. See [06 - Testing](06-testing.md) and the validator in [tools/validate.mjs](../../tools/validate.mjs).

## Documentation checklist (enforced by `tools/validate.mjs`)

- `README.md` has `## What it creates`, `## Inputs`, `## Outputs`, a usage snippet, a cost/cleanup note, and a link to `examples/basic`.
- Every variable and output is mentioned in the README tables.
- Every output is referenced by `examples/basic` so a broken output fails validation.
