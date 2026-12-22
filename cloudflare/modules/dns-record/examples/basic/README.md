# cloudflare/dns-record - basic example

Creates a proxied `A` record `acme-demo-dev` in your zone pointing at `203.0.113.10`.

## Run it

```bash
export CLOUDFLARE_API_TOKEN="<token with Zone.DNS Edit on the zone>"
cp terraform.tfvars.example terraform.tfvars
# replace zone_id with your zone's 32-character hex ID and record_content with your origin address
terraform init
terraform plan
terraform apply
```

## Verify

```bash
dig +short "$(terraform output -raw record_hostname)"
curl -sI "https://$(terraform output -raw record_hostname)/" | head -n 1
```

Expected outputs:

- `record_id` - 32-character record ID
- `record_name` - `acme-demo-dev`
- `record_hostname` - `acme-demo-dev.<your-zone>`
- `record_proxied` - `true`

`dig` answers with Cloudflare proxy addresses rather than the origin because `record_proxied` is `true`; the Cloudflare dashboard DNS list shows the record with an orange cloud.

## Destroy / cost

Records are free. `terraform destroy` removes the record, so the hostname stops resolving immediately.

Back to the module: [../../README.md](../../README.md)
