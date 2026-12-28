# Contributing

Thanks for considering a contribution to `terraform-libraries`. This repository is a curated template pack: small, secure-by-default Terraform modules, runnable examples and end-to-end use cases. Every file is a static template - nothing is applied by the maintainers, and no real credentials, account IDs or domains belong in a pull request.

## Ground rules

- **No live cloud calls.** Do not run `terraform apply` or `terraform import` against a real account to author a change, and never commit state, plans, kubeconfigs or credentials.
- **Placeholders only.** Use `<ACCOUNT_ID>`, `<PROJECT_ID>`, `example.com`, `00000000000000000000000000000000` and `203.0.113.10`. `terraform.tfvars.example` files must never contain usable secrets.
- **Do not invent resource arguments.** Use stable, well-documented resources and arguments; if an argument is version-sensitive, say so in the module README and keep the `~>` provider pin.
- **No stubs.** The validator rejects `TODO`, `FIXME` and `TBD` markers.
- **Plain Markdown, relative links only.** No external images or badges; every link must resolve inside the repository.

## Repository layout

```text
terraform-core/         language, state, module design, pinning, testing, CI + standard-tags module
<provider>/             aws, azure, gcp, kubernetes, helm, docker, cloudflare, github, grafana
  README.md             provider guide: auth, naming, conventions, troubleshooting
  backend.tf.example    remote state template
  modules/<module>/     main.tf, variables.tf, outputs.tf, versions.tf, README.md, examples/basic/
  examples/<example>/   runnable composition root
use-cases/              common/, mid/, heavy/ - 48+ recipes in a fixed nine-section format
tools/                  stdlib-only validator, link checker, Markdown linter, site builder
```

## Adding a module

Copy the layout of an existing module and keep the conventions:

1. `versions.tf`: `required_version = ">= 1.5"` and a `~>` provider constraint. Modules never contain `provider` or `backend` blocks.
2. `variables.tf`: explicit `type`, non-empty `description`, a safe `default` when sensible, `validation` blocks for real constraints and `sensitive = true` for secrets.
3. `main.tf`: derive names from `name_prefix` and `environment` (`<name_prefix>-<environment>-<suffix>`), tag with `project`, `environment` and `managed_by = "terraform"`, and stay secure by default.
4. `outputs.tf`: every output has a `description`; every output is consumed by the module's `examples/basic/`.
5. `README.md`: one-line purpose, "What it creates" table, Inputs and Outputs tables naming every variable and output, usage snippet, cost/cleanup note and a link to `examples/basic`.
6. `examples/basic/`: `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars.example`, `README.md` with init/plan/apply/destroy steps and the expected outputs.
7. Add the module and its example to the provider `README.md` table.
8. Optional but encouraged: add `tests/<name>.tftest.hcl` using `mock_provider` and `command = plan` so the module's defaults and `validation` blocks are exercised without cloud credentials.

## Adding a use case

Create `use-cases/<tier>/<ID>-<kebab-case>.md` (for example `use-cases/common/C1.19-example.md`), index it in `use-cases/README.md`, and use exactly these sections in order:

`Goal` -> `Architecture` -> `Modules used` -> `Code / files` -> `Run it` -> `Verify` -> `Destroy / cost` -> `Read it` -> `Pitfalls & production hardening`

Every section must contain real content (no stubs). Verify commands are read-only and are followed by the expected result.

## Before you open a pull request

```bash
node tools/validate.mjs --static-only   # structure, naming, docs coverage, secret patterns
node tools/check-links.mjs              # every relative Markdown link resolves
node tools/lint-markdown.mjs            # Markdown hygiene
terraform fmt -check -recursive
node tools/validate.mjs                 # terraform init -backend=false + validate + tests
```

Run `terraform fmt -recursive` before committing. If `terraform` or `tflint` is not installed, the scripts print a clear `SKIPPED` notice instead of failing.

## Pull requests

- Keep one logical change per pull request; describe what changed and why.
- State which checks you ran and paste the relevant summary lines.
- Update the counts in the root `README.md` and `use-cases/README.md` when you add modules, examples or use cases.
- Note user-visible changes under `Unreleased` in [CHANGELOG.md](CHANGELOG.md).
- By contributing you agree that your contributions are licensed under the [MIT License](LICENSE).
