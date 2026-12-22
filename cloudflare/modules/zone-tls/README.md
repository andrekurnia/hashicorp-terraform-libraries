# cloudflare/zone-tls

Hardens edge TLS for one Cloudflare zone: strict SSL to the origin, TLS 1.2 minimum, TLS 1.3, always-use-HTTPS, automatic HTTPS rewrites and an HSTS header.

## What it creates

| Resource | Purpose |
|---|---|
| `cloudflare_zone_settings_override` | Zone settings with `ssl`, `min_tls_version`, `tls_1_3`, `always_use_https`, `automatic_https_rewrites` and a `security_header` block enabling HSTS (`max_age`, `include_subdomains`, `preload`, `nosniff`). |

Minimum provider version: `cloudflare/cloudflare ~> 4.0`. This module is a per-zone singleton: it has no `name_prefix` because the zone itself is the name, and it manages the listed settings for the whole zone.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `zone_id` | `string` | n/a | Cloudflare zone ID whose TLS settings are managed. |
| `ssl_mode` | `string` | `"strict"` | One of `strict`, `full`. |
| `min_tls_version` | `string` | `"1.2"` | One of `1.2`, `1.3`. |
| `tls_1_3_enabled` | `bool` | `true` | Enable TLS 1.3. |
| `always_use_https` | `bool` | `true` | Redirect HTTP to HTTPS at the edge. |
| `hsts_max_age` | `number` | `31536000` | HSTS max-age in seconds (0-31536000). |
| `hsts_include_subdomains` | `bool` | `true` | Apply HSTS to every subdomain. |
| `hsts_preload` | `bool` | `true` | Emit the preload directive. |

## Outputs

| Name | Description |
|---|---|
| `settings_id` | ID of the zone settings override resource. |
| `ssl_mode` | SSL mode applied to the zone. |
| `min_tls_version` | Minimum TLS version applied to the zone. |

## Usage

```hcl
module "zone_tls" {
  source = "./modules/zone-tls"

  zone_id = "00000000000000000000000000000000"
}
```

`strict` requires a certificate on the origin that matches the hostname (for example a Cloudflare Origin CA certificate or a publicly trusted one). Switch to `full` only as a temporary step while the origin certificate is fixed. `hsts_preload = true` with `include_subdomains = true` is a long-lived commitment for the whole zone; set both to conservative values for new zones.

## Cost and cleanup

Free; settings are plan features you already pay for. `terraform destroy` only drops the override from state and leaves the current Cloudflare settings in place; reset them in the dashboard if you want the old behaviour back.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
