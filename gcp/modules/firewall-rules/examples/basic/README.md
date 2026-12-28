# gcp/firewall-rules - basic example

Adds three firewall rules to the project's `default` VPC: `acme-demo-dev-web` (TCP 80/443 from Google load balancer ranges to tagged `web` instances), `acme-demo-dev-deny-ssh-from-anywhere` (egress deny on TCP 22) and the IAP-only SSH rule `acme-demo-dev-allow-iap-ssh` (TCP 22 from `35.235.240.0/20`).

## Run it

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# change project to your own project ID
terraform init
terraform plan
terraform apply
```

`plan` shows 3 firewall rules to add and one data source read of the `default` network. If the project has no `default` VPC, create one or pass your own network name.

## Verify

```bash
gcloud compute firewall-rules list \
  --filter="name~'^acme-demo-dev-'" \
  --format='table(name,direction,priority,sourceRanges.list(),allowed[].map().firewall_rule().list(),denied[].map().firewall_rule().list())'
```

Expected outputs:

- `rule_names` - map with keys `web` and `deny-ssh-from-anywhere` mapped to `acme-demo-dev-web` and `acme-demo-dev-deny-ssh-from-anywhere`
- `rule_self_links` - map of rule key to its `https://www.googleapis.com/compute/v1/projects/.../firewalls/...` self link
- `iap_ssh_rule_name` - `acme-demo-dev-allow-iap-ssh`
- `firewall_names` - list of all three rule names

The list shows three INGRESS/EGRESS rules with priorities 1000 and 2000; no rule allows TCP 22 from `0.0.0.0/0`.

## Destroy / cost

Firewall rules are free. `terraform destroy` deletes all three rules, including the IAP SSH rule - remove the rules you did not create by hand before relying on them.
