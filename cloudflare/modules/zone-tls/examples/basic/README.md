# cloudflare/zone-tls - basic example

Applies strict SSL, TLS 1.2 minimum with TLS 1.3, always-use-HTTPS, automatic HTTPS rewrites and a one-year HSTS header with subdomains and preload to one zone.

## Run it

```bash
export CLOUDFLARE_API_TOKEN="<token with Zone Settings Edit on the zone>"
cp terraform.tfvars.example terraform.tfvars
# replace zone_id with your zone's 32-character hex ID
terraform init
terraform plan
terraform apply
```

## Verify

```bash
curl -sI "https://<your-zone>/" | grep -i '^strict-transport-security'
curl -sI "http://<your-zone>/" | head -n 1
curl -sI --tls-max 1.1 "https://<your-zone>/" 2>&1 | head -n 1
```

Expected outputs:

- `settings_id` - zone ID of the settings override
- `ssl_mode` - `strict`
- `min_tls_version` - `1.2`

The first request returns `strict-transport-security: max-age=31536000; includeSubDomains; preload; nosniff`; plain HTTP answers `301` to HTTPS; TLS 1.1 connections are refused. The Cloudflare dashboard SSL/TLS overview shows Full (strict).

## Destroy / cost

Free. `terraform destroy` removes the override from state without reverting the zone settings; change them in the dashboard if needed.

Back to the module: [../../README.md](../../README.md)
