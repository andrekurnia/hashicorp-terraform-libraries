# standard-tags

Provider-agnostic module that normalises the `project`, `environment` and `managed_by` tags used across this pack and derives a consistent name prefix.

## What it creates

This module creates no cloud resources. It computes values only:

| Item | Notes |
|---|---|
| `tags` map | `project`, `environment`, `managed_by = "terraform"`, optional `owner` and `cost_center`, then `extra_tags` merged last so callers can override. |
| `name_prefix` | `<name_prefix>-<environment>`, validated by a `check` block to stay within 32 characters. |
| Input validation | Regex/allow-list validation on `project`, `environment` and `name_prefix`. |

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier (lowercase letters, digits, hyphens). |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive resource names. |
| `owner` | `string` | `""` | Team or person accountable; omitted from the tag map when empty. |
| `cost_center` | `string` | `""` | Cost centre or budget code; omitted when empty. |
| `extra_tags` | `map(string)` | `{}` | Additional tags merged last; overrides standard keys. |

## Outputs

| Name | Description |
|---|---|
| `tags` | Merged tag map for any provider that accepts a `map(string)` of tags or labels. |
| `name_prefix` | Derived `<name_prefix>-<environment>` string. |

## Usage

```hcl
module "standard_tags" {
  source      = "./modules/standard-tags"
  project     = "payments"
  environment = "prod"
  name_prefix = "payments-api"
  owner       = "platform-team"
  cost_center = "cc-1234"
}

resource "aws_s3_bucket" "example" {
  bucket = "${module.standard_tags.name_prefix}-data"
  tags   = module.standard_tags.tags
}
```

For GCP labels, keys must be lowercase and values must match `[a-z0-9_-]{0,63}`; keep `project`, `environment`, `owner` and `cost_center` values lowercase.

## Cost and cleanup

No infrastructure is created, so there is no cost and nothing to destroy. The module is pure computation and can be reused by any root module.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
