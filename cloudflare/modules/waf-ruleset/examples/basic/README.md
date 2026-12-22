# cloudflare/waf-ruleset - basic example

Creates the custom firewall ruleset `acme-demo-dev-waf` with one rule that blocks requests to any path containing `/admin` unless the client address is `203.0.113.10`.

## Run it

```bash
export CLOUDFLARE_API_TOKEN="<token with Zone WAF Edit on the zone>"
cp terraform.tfvars.example terraform.tfvars
# replace zone_id with your zone's 32-character hex ID
terraform init
terraform plan
terraform apply
```

## Verify

```bash
curl -s -o /dev/null -w '%{http_code}\n' "https://<your-zone>/admin"
```

Expected outputs:

- `ruleset_id` - 32-character ruleset ID
- `ruleset_name` - `acme-demo-dev-waf`
- `rule_count` - `1`

The zone's Security -> Events page lists the rule name and blocked requests; `curl` returns Cloudflare's `403` block page for `/admin` from any address other than `203.0.113.10`. If the response is not blocked, confirm this ruleset is the zone's deployed custom firewall ruleset.

## Destroy / cost

Free on plans that include custom rules. `terraform destroy` deletes the ruleset and the rule stops blocking traffic.

Back to the module: [../../README.md](../../README.md)
