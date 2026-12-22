# 01 - Language fundamentals

The conventions below are used in every module in this pack. Run [../examples/local-module](../examples/local-module/README.md) alongside this chapter.

## Variables

Every input variable needs an explicit `type`, a non-empty `description`, and a `default` only when a safe default exists. Real constraints belong in `validation` blocks so mistakes fail before a plan touches any cloud.

```hcl
variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}
```

- Mark credentials and anything secret with `sensitive = true`; never give them a default.
- Prefer stable primitive types (`string`, `number`, `bool`) at the boundary and structured types (`list`, `map`, `set`, `object`) for grouped settings.
- `optional()` object attributes (Terraform 1.3+) let you add fields without breaking existing callers, for example `optional(string, "default")`.

## Locals, naming and tags

`locals` hold derived values so resources stay declarative. Every module in this pack derives names from `name_prefix` and merges a single tag map:

```hcl
locals {
  name = "${var.name_prefix}-${var.environment}-logs"
  tags = merge(
    { project = var.project, environment = var.environment, managed_by = "terraform" },
    var.tags,
  )
}
```

No hardcoded resource names and no per-resource tag maps. The provider-agnostic reference implementation is [../modules/standard-tags](../modules/standard-tags/README.md).

## Iteration: `for_each` before `count`

Use `for_each` over a map or set when instances have identities. Removing an entry removes exactly one resource instead of shifting every index, which is the classic `count` failure mode.

```hcl
resource "terraform_data" "service" {
  for_each = toset(["api", "worker", "scheduler"])
  input    = { name = "${var.name_prefix}-${each.key}" }
}
```

See [../examples/local-module](../examples/local-module/README.md) and the use case [C1.17](../../use-cases/common/C1.17-first-module-locals-for-each-outputs.md).

## Conditionals and `dynamic` blocks

- Conditional expression: `var.enable_flow_logs ? 1 : 0` or, cleaner, `for_each = var.enable_feature ? toset(["enabled"]) : toset([])`.
- `dynamic "block" { for_each = ... content { ... } }` avoids duplicating optional nested blocks. Keep dynamic blocks shallow; if you need many, split the module.

## Lifecycle and dependencies

- `create_before_destroy = true` when replacing a resource must not cause downtime (for example, a DNS record pointing at a replacement load balancer).
- `ignore_changes` for attributes owned by an autoscaler or another controller, never as a blanket fix for drift.
- `prevent_destroy = true` on stateful resources (databases, state buckets); remove it deliberately during a decommission.
- Terraform infers dependencies from references. Use `depends_on` only when a dependency exists without a reference, such as an IAM policy that must exist before an instance starts.

## Preconditions, check blocks and `terraform_data`

- `variable` validation checks inputs; `lifecycle { precondition { ... } }` checks assumptions about existing objects at plan time.
- `check "name" { assert { condition = ..., error_message = "..." } }` emits warnings during plan/apply without blocking; [../modules/standard-tags/main.tf](../modules/standard-tags/main.tf) uses it for the derived name length.
- `terraform_data` is a built-in resource for storing values in state without any provider. The [../examples/testing](../examples/testing/README.md) example uses it to demonstrate tests without cloud accounts.

## Refactoring safely

- `moved { from = aws_s3_bucket.old to = aws_s3_bucket.new }` renames an address in state without destroying anything.
- `import { to = ..., id = "..." }` brings an existing object under management; commit the block so the import is repeatable.
- `removed { from = ... lifecycle { destroy = false } }` stops managing an object without deleting it.

## Outputs

Every output has a `description`. Expose identifiers and facts callers compose with (ARNs, IDs, names), not entire resource objects. Mark outputs that contain secrets with `sensitive = true`.

```hcl
output "bucket_arn" {
  description = "ARN of the bucket."
  value       = aws_s3_bucket.this.arn
}
```

The validator (`tools/validate.mjs`) enforces the mechanical rules from this chapter: declared variables are used, referenced variables are declared, every variable has a type and description, and every module output is referenced by its `examples/basic` root.
