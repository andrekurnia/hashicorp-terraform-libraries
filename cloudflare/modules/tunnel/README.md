# cloudflare/tunnel

Cloudflare Tunnel `<name_prefix>-<environment>-<tunnel_suffix>` with remotely managed ingress rules and optional proxied CNAME records that expose private origins without opening inbound firewall ports.

## What it creates

| Resource | Purpose |
|---|---|
| `cloudflare_tunnel` | Tunnel with `config_src = "cloudflare"`, the account ID and the shared `tunnel_secret`. |
| `cloudflare_tunnel_config` | Ingress list mapping each hostname to a local service URL, ending with a catch-all `http_status:404`. |
| `cloudflare_record` | When `manage_dns = true`, one proxied CNAME per ingress hostname pointing at `<tunnel_id>.cfargotunnel.com` in `zone_id`. |

Minimum provider version: `cloudflare/cloudflare ~> 4.0`. A `check` block fails the run when `manage_dns = true` but `zone_id` is null. The tunnel only carries traffic once a `cloudflared` connector runs with the tunnel token (or credentials file) on the private network; this module does not install the connector.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the tunnel name. |
| `tunnel_suffix` | `string` | `"tunnel"` | Suffix appended to the derived name. |
| `account_id` | `string` | n/a | Cloudflare account ID that owns the tunnel. |
| `tunnel_secret` | `string` (sensitive) | n/a | Base64 32-byte secret shared with cloudflared. |
| `ingress_rules` | `list(object({ hostname = string, service = string }))` | n/a | Public hostname to local service mappings. |
| `manage_dns` | `bool` | `true` | Create proxied CNAME records for every hostname. |
| `zone_id` | `string` | `null` | Zone for the CNAME records; required when `manage_dns` is true. |

## Outputs

| Name | Description |
|---|---|
| `tunnel_id` | ID of the Cloudflare tunnel. |
| `tunnel_name` | Name of the Cloudflare tunnel. |
| `tunnel_cname` | CNAME target `<tunnel_id>.cfargotunnel.com`. |
| `dns_record_ids` | Map of ingress hostname to DNS record ID. |

## Usage

```hcl
module "tunnel" {
  source = "./modules/tunnel"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-internal"
  account_id  = "00000000000000000000000000000000"
  zone_id     = "00000000000000000000000000000000"

  tunnel_secret = var.tunnel_secret # sensitive variable, never a literal in code

  ingress_rules = [
    { hostname = "admin.example.com", service = "http://localhost:8080" },
  ]
}
```

Generate the secret with `openssl rand -base64 32` and pass it through a sensitive variable or your secrets manager; keep it out of committed `terraform.tfvars`. Give the API token only `Account Tunnel Edit` and `Zone DNS Edit` on the specific zone. Point `service` at `http://localhost:<port>` for a web app, or `http://<docker-service>:<port>` for a container on the connector's host.

## Cost and cleanup

Tunnels are free on all Cloudflare plans. `terraform destroy` deletes the tunnel, its configuration and the DNS records; any `cloudflared` connector using the tunnel stops serving traffic and must be uninstalled separately.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
