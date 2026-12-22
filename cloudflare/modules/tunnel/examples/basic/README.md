# cloudflare/tunnel - basic example

Creates tunnel `acme-demo-dev-tunnel` configured from Cloudflare with one ingress rule mapping `app.example.com` to `http://localhost:8080`, plus a catch-all `404`. DNS management is off, so you can review the tunnel before pointing a real hostname at it.

## Run it

```bash
export CLOUDFLARE_API_TOKEN="<token with Account Tunnel Edit>"
cp terraform.tfvars.example terraform.tfvars
# replace account_id with your account ID and tunnel_secret with: openssl rand -base64 32
terraform init
terraform plan
terraform apply
```

## Verify

```bash
cloudflared tunnel run --token "<tunnel token from the Cloudflare dashboard or API>" &
sleep 5
cloudflared tunnel info "$(terraform output -raw tunnel_id)"
```

Expected outputs:

- `tunnel_id` - UUID of the tunnel
- `tunnel_name` - `acme-demo-dev-tunnel`
- `tunnel_cname` - `<tunnel_id>.cfargotunnel.com`
- `dns_record_ids` - `{}` because `manage_dns = false`

`cloudflared tunnel info` lists one active connector for the tunnel. To publish the hostname, set `manage_dns = true` and `zone_id` so the proxied CNAME `<hostname> -> <tunnel_id>.cfargotunnel.com` is created for you.

## Destroy / cost

Tunnels are free. `terraform destroy` deletes the tunnel and its configuration; stop any `cloudflared` connector you started for it. The example itself creates no DNS records.

Back to the module: [../../README.md](../../README.md)
