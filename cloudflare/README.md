# cloudflare

Reusable Terraform modules, runnable examples and a provider guide for Cloudflare DNS, TLS, WAF and Tunnel resources (`cloudflare/cloudflare ~> 4.0`).

## What it manages

| Area | Modules |
|---|---|
| DNS | One record per module: A, AAAA, CNAME, TXT or MX, proxied by default. |
| TLS | Zone TLS and HTTPS settings with HSTS. |
| Firewall | Custom WAF ruleset with ordered rules and explicit actions. |
| Tunnels | Cloudflare Tunnel with ingress rules and optional CNAME records for private origins. |

The `examples/zone-hardening` root applies TLS, DNS and WAF modules to one zone.

Provider version note: this pack pins `~> 4.0`. Newer majors (5.x) exist with a different resource layout (for example `cloudflare_dns_record`, `cloudflare_zone_setting`, `cloudflare_rulesets`); upgrade one major at a time with `terraform init -upgrade` and `terraform validate` on every root after reading the provider migration guide.

## Authentication

Use a scoped API token, never the Global API Key and never an email/password pair:

- **Local development:** `export CLOUDFLARE_API_TOKEN="..."` before running Terraform. The provider block stays empty and reads the token from the environment.
- **CI / GitHub Actions:** store the token as an encrypted secret (or fetch it from a secrets manager via OIDC) and expose it only to the apply step as `CLOUDFLARE_API_TOKEN`. Never echo it.
- **Least privilege:** scope tokens to the specific zone and the permissions each root needs, for example `Zone.DNS Edit`, `Zone Settings Edit`, `Zone WAF Edit`, `Account Tunnel Edit`. Create separate tokens per pipeline when roots manage different things.

Tokens are short-lived (rotatable) credentials; keep them out of `.tfvars`, state files and logs. The secret for a Tunnel is generated with `openssl rand -base64 32` and passed as a sensitive variable.

## Zone, record and naming conventions

- Provider block lives at the root (`provider "cloudflare" {}`); modules never configure a provider or embed credentials.
- `zone_id` and `account_id` are explicit inputs; never hardcode them in modules.
- Record names default to `<name_prefix>-<environment>`; pass `record_name` (relative label, FQDN, or `"@"`) to choose another name. Ruleset names are `<name_prefix>-<environment>-waf`; tunnel names are `<name_prefix>-<environment>-<tunnel_suffix>`.
- Proxied records must use `ttl = 1` and can only be `A`, `AAAA` or `CNAME`; the `dns-record` module enforces this in `check` blocks.
- TLS settings are per-zone singletons managed by `zone-tls` without a `name_prefix`; only one root should own them.

## Modules

| Module | Purpose | README |
|---|---|---|
| `dns-record` | One proxied-by-default DNS record with type and proxied checks. | [modules/dns-record](modules/dns-record/README.md) |
| `zone-tls` | Strict SSL, TLS minimum, TLS 1.3, always-use-HTTPS and HSTS. | [modules/zone-tls](modules/zone-tls/README.md) |
| `waf-ruleset` | Custom firewall ruleset with ordered rules and bounded actions. | [modules/waf-ruleset](modules/waf-ruleset/README.md) |
| `tunnel` | Tunnel with remote ingress config and optional CNAME records. | [modules/tunnel](modules/tunnel/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `dns-record` basic | Proxied `A` record. | [modules/dns-record/examples/basic](modules/dns-record/examples/basic/README.md) |
| `zone-tls` basic | Zone TLS hardening. | [modules/zone-tls/examples/basic](modules/zone-tls/examples/basic/README.md) |
| `waf-ruleset` basic | Custom WAF ruleset with one block rule. | [modules/waf-ruleset/examples/basic](modules/waf-ruleset/examples/basic/README.md) |
| `tunnel` basic | Tunnel with ingress config only. | [modules/tunnel/examples/basic](modules/tunnel/examples/basic/README.md) |
| `zone-hardening` | TLS + DNS + WAF in one root. | [examples/zone-hardening](examples/zone-hardening/README.md) |

## Before you apply

- [ ] `CLOUDFLARE_API_TOKEN` is set for the right account and zone, and `curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" https://api.cloudflare.com/client/v4/user/tokens/verify` reports `"status":"active"`.
- [ ] `zone_id` and `account_id` are real 32-character hex IDs from the Cloudflare dashboard (placeholders `0000...` fail validation or return `not found`).
- [ ] The origin serves a valid certificate for `ssl_mode = "strict"`, otherwise visitors get `525`/`526` after hardening.
- [ ] HSTS preload is a long-lived commitment for the whole zone; confirm every subdomain is HTTPS-only before enabling it.
- [ ] DNS changes are planned and reviewed; deleting a live record or tunnel breaks traffic immediately.
- [ ] Remote state configured; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: DNS, TLS and tunnels are free on typical plans; custom rule counts depend on the plan.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. Any state backend works; see [terraform-core/backend.tf.example](../terraform-core/backend.tf.example).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Invalid access token` or `Authentication error` | `CLOUDFLARE_API_TOKEN` missing, expired or wrong account. | Export a fresh scoped token; verify it with the token verify endpoint. |
| `403 Forbidden` on a specific resource | Token lacks the scoped permission. | Add `Zone.DNS Edit`, `Zone Settings Edit`, `Zone WAF Edit` or `Account Tunnel Edit` for the target zone/account. |
| `zone not found` | Wrong `zone_id` or token scoped to a different zone. | Copy the zone ID from the zone overview and re-scope the token. |
| Visitors see `526 Invalid SSL certificate` | `ssl_mode = "strict"` but the origin certificate does not match. | Install a valid origin certificate (Cloudflare Origin CA or public CA), or use `full` only temporarily. |
| `proxied = true is only valid for A, AAAA and CNAME` | TXT or MX record with proxy enabled. | Set `proxied = false` for TXT and MX records. |
| Rule rejected with a filter parse error | Invalid Cloudflare Rules expression. | Test the expression in Security -> Custom rules in the dashboard, then copy it into `rules`. |
| `tunnel_secret` validation error | Placeholder or too short. | Generate with `openssl rand -base64 32` and pass as a sensitive variable. |
| Tunnel shows no traffic | No `cloudflared` connector running, or DNS not managed. | Run `cloudflared tunnel run` on the private network; set `manage_dns = true` with a `zone_id`. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`). Keep `zone_id`, `account_id` and the standard naming inputs explicit.
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [zone-hardening](examples/zone-hardening/README.md) does.
- For origin infrastructure behind Cloudflare use [aws](../aws/README.md), [azure](../azure/README.md), [gcp](../gcp/README.md) or [docker](../docker/README.md).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
