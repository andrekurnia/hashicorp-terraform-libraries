# 03 - Workspaces vs per-env directories

Terraform gives you two built-in ways to run the same configuration for several environments. This pack ships runnable versions of both: [../examples/per-env-dev](../examples/per-env-dev/README.md) + [../examples/per-env-prod](../examples/per-env-prod/README.md) and [../examples/workspaces](../examples/workspaces/README.md).

## Side by side

| Concern | Per-environment roots | Workspaces (one root) |
|---|---|---|
| State separation | Separate backend key per root | Automatic per-workspace key (`env:/<workspace>/...` on S3) |
| Configuration drift | Explicit: each root has its own tfvars and can pass different inputs | Same code path, differences hidden in `terraform.workspace` lookups |
| Accidental cross-env apply | Harder: you must `cd` to another root and use its backend | Easy: one `terraform workspace select` mistake targets production |
| Provider/backend differences | Natural: different accounts, regions or credentials per root | Awkward: provider config is identical unless you branch on `terraform.workspace` |
| Reviewability | `git diff` shows exactly what changes for an environment | Environment-specific behavior hides inside conditionals |
| Extra tooling | None | None (built in) |

## Decision guide

Choose **per-environment directories** when:

- environments live in different accounts/subscriptions/projects;
- production changes need different approval or credentials;
- you want production configuration reviewable on its own.

This is the default recommendation of this pack. [M1.13 per-environment roots](../../use-cases/mid/M1.13-per-environment-roots.md) walks through the layout.

Choose **workspaces** when:

- environments are short-lived and identical in shape (review apps, per-developer sandboxes, ephemeral test stacks);
- you genuinely share one root and one credential scope;
- you accept that selecting a workspace is a safety-critical step.

## Layout that works well

```text
environments/
  dev/    main.tf variables.tf outputs.tf versions.tf backend.tf terraform.tfvars.example
  prod/   main.tf variables.tf outputs.tf versions.tf backend.tf terraform.tfvars.example
modules/                # shared child modules, versioned by tag or registry
```

Rules that keep this maintainable:

1. Roots contain wiring only: backend, provider, module calls, inputs, outputs. No resources unless a resource cannot live in a module.
2. Environment differences are inputs (`terraform.tfvars`), not copy-pasted code.
3. Shared modules are referenced by relative path locally and by pinned version (`?ref=v1.4.0`) once they are reused across repositories; see [04 - Module design](04-module-design.md).
4. Each root has its own backend key; never share state between environments.

## Workspace guardrails

If you do use workspaces, make the environment explicit in code and fail closed:

```hcl
locals {
  environments = ["dev", "staging", "prod"]
  is_known     = contains(local.environments, terraform.workspace)
}

check "known_workspace" {
  assert {
    condition     = local.is_known || terraform.workspace == "default"
    error_message = "Create a workspace named dev, staging or prod before applying; the default workspace is treated as dev."
  }
}
```

Additional practices:

- Store the workspace-to-configuration map in one `locals` block, as [../examples/workspaces/main.tf](../examples/workspaces/main.tf) does.
- Never gate `prevent_destroy` or resource counts on `terraform.workspace` when per-env roots would make the difference visible in review.
- Print the selected workspace in CI logs (`terraform workspace show`) before `plan` and `apply`.

## Related use cases

- [M1.13 Per-environment roots with shared modules](../../use-cases/mid/M1.13-per-environment-roots.md)
- [M1.12 Composing modules with `for_each`](../../use-cases/mid/M1.12-for-each-many-of-a-kind.md)
- [H1.2 Landing-zone module hierarchy](../../use-cases/heavy/H1.2-landing-zone-module-hierarchy.md)
