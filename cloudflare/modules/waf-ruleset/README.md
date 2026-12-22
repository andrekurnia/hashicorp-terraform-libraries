# cloudflare/waf-ruleset

Custom WAF ruleset `<name_prefix>-<environment>-waf` in the `http_request_firewall_custom` phase: ordered rules with Cloudflare filter expressions and explicit actions.

## What it creates

| Resource | Purpose |
|---|---|
| `cloudflare_ruleset` | Zone ruleset named `<name_prefix>-<environment>-waf` with one rule per `rules` entry (`action`, `description`, `expression`, `enabled`). |

Minimum provider version: `cloudflare/cloudflare ~> 4.0`. Allowed actions are `block`, `managed_challenge`, `js_challenge` and `log`, which need no extra parameters. A zone can hold several custom rulesets in this phase but Cloudflare evaluates only the one assigned as the zone's custom firewall entrypoint; check the account's existing rulesets before adding another.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the ruleset name. |
| `zone_id` | `string` | n/a | Cloudflare zone ID that owns the ruleset. |
| `rules` | `list(object({ description = string, expression = string, action = string, enabled = optional(bool, true) }))` | n/a | Custom firewall rules evaluated in order. |

## Outputs

| Name | Description |
|---|---|
| `ruleset_id` | ID of the custom firewall ruleset. |
| `ruleset_name` | Name of the custom firewall ruleset. |
| `rule_count` | Number of rules in the ruleset. |

## Usage

```hcl
module "waf_ruleset" {
  source = "./modules/waf-ruleset"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-shop"
  zone_id     = "00000000000000000000000000000000"

  rules = [
    {
      description = "Block admin path from outside the office"
      expression  = "(http.request.uri.path contains \"/admin\" and ip.src ne 203.0.113.10)"
      action      = "block"
    },
  ]
}
```

Start new rules with `action = "log"` and `enabled = true` to observe matches in Security Events before switching to `managed_challenge` or `block`. Expressions use the Cloudflare Rules language; a rule that never matches or fails to parse is rejected at apply time.

## Cost and cleanup

Custom rules are included in the plan's allowance (Free plans allow a small number of custom rules; check limits before adding many). `terraform destroy` deletes the ruleset and every rule stops being evaluated.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
