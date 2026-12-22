# cloudflare/zone-hardening - edge hardening example

Composes `zone-tls`, `dns-record` and `waf-ruleset` in one root: strict TLS with HSTS on the zone, a proxied `A` record `app` pointing at the origin address, and custom firewall ruleset `acme-demo-dev-waf` with one blocking rule and one logging rule.

## What it creates

| Layer | Resources |
|---|---|
| TLS | `cloudflare_zone_settings_override` with strict SSL, TLS 1.2 minimum, TLS 1.3, always-use-HTTPS and one-year HSTS with preload. |
| DNS | Proxied `A` record `app` in the zone pointing at `var.origin_ip`. |
| WAF | `cloudflare_ruleset` `acme-demo-dev-waf` with a `block` rule on `/admin` and a `log` rule on `debug=true` queries. |

## Run it

```bash
export CLOUDFLARE_API_TOKEN="<token with Zone Settings Edit, Zone DNS Edit and Zone WAF Edit on the zone>"
cp terraform.tfvars.example terraform.tfvars
# replace zone_id with your zone's 32-character hex ID and origin_ip with your origin address
terraform init
terraform plan
terraform apply
```

## Verify

```bash
HOST="$(terraform output -raw record_hostname)"
curl -sI "https://${HOST}/" | grep -i '^strict-transport-security'
curl -s -o /dev/null -w '%{http_code}\n' "https://${HOST}/admin"
curl -sI "http://${HOST}/" | head -n 1
```

Expected outputs:

- `ssl_mode` - `strict`
- `min_tls_version` - `1.2`
- `record_hostname` - `app.<your-zone>`
- `record_proxied` - `true`
- `ruleset_name` - `acme-demo-dev-waf`
- `rule_count` - `2`

The HTTPS response carries the HSTS header with `includeSubDomains; preload`, `/admin` returns Cloudflare's `403` block page, and plain HTTP answers `301` to HTTPS. Because `ssl_mode = strict`, the origin must present a certificate valid for the hostname or visitors see `526`/`525` errors.

## Destroy / cost

Free on typical plans. `terraform destroy` deletes the DNS record and the WAF ruleset but leaves the zone TLS settings as applied; revert them in the dashboard if required.

See [M1.9](../../../use-cases/mid/M1.9-cloudflare-edge-hardening.md) for the guided walkthrough.
