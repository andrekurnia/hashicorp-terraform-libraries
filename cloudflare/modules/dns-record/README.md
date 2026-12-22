# cloudflare/dns-record

One DNS record in a Cloudflare zone, proxied by default, named `<name_prefix>-<environment>` unless `record_name` overrides it.

## What it creates

| Resource | Purpose |
|---|---|
| `cloudflare_record` | Record of type `A`, `AAAA`, `CNAME`, `TXT` or `MX` with `content`, `proxied`, `ttl`, optional `priority` and a `comment`; `check` blocks reject `proxied = true` for non-proxyable types or with a fixed TTL. |

Minimum provider version: `cloudflare/cloudflare ~> 4.0`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the record name when `record_name` is null. |
| `zone_id` | `string` | n/a | Cloudflare zone ID that owns the record. |
| `record_name` | `string` | `null` | Record name relative to the zone, FQDN, or `"@"` for the apex. Null derives `<name_prefix>-<environment>`. |
| `type` | `string` | `"A"` | One of `A`, `AAAA`, `CNAME`, `TXT`, `MX`. |
| `content` | `string` | n/a | Record value. |
| `proxied` | `bool` | `true` | Route traffic through the Cloudflare proxy. |
| `ttl` | `number` | `1` | `1` for automatic, or 60-86400 seconds. |
| `priority` | `number` | `null` | MX priority (0-65535). |
| `comment` | `string` | `"Managed by Terraform"` | Comment stored with the record. |

## Outputs

| Name | Description |
|---|---|
| `record_id` | ID of the DNS record. |
| `record_name` | Record name as stored in the zone. |
| `record_hostname` | Fully qualified hostname. |
| `record_proxied` | Whether the record is proxied. |

## Usage

```hcl
module "dns_record" {
  source = "./modules/dns-record"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-shop"
  zone_id     = "00000000000000000000000000000000"

  record_name = "shop"
  type        = "A"
  content     = "203.0.113.10"
}
```

With `proxied = true`, Cloudflare hides the origin IP and applies TLS, WAF and caching rules from the zone. TXT and MX records must use `proxied = false`.

## Cost and cleanup

Records are free. `terraform destroy` deletes the record; remove traffic from it or add the replacement record in the same apply first to avoid a DNS outage.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
