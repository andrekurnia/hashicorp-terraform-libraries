# grafana/alerting - basic example

Creates folder `acme-demo-dev-dashboards` (through the sibling folder-dashboard module), an email contact point, a message template and a rule group `acme-demo-dev-oncall` that fires when `up == 0` holds for 5 minutes on an existing Prometheus data source.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set grafana_url and grafana_auth, and datasource_uid to an existing Prometheus data source
terraform init
terraform plan
terraform apply
```

What you should see: 4 resources added (folder, contact point, message template, rule group).

## Verify

Open Grafana -> Alerting -> Alert rules; folder `acme-demo-dev-dashboards` contains rule group `acme-demo-dev-oncall` with one rule in Normal state. Open Alerting -> Contact points; `acme-demo-dev-oncall` lists your email address. The rule alone does not send mail until you route it in Notification policies.

Expected outputs:

- `folder_uid` - generated UID of the folder
- `contact_point_name` - `acme-demo-dev-oncall`
- `message_template_name` - `acme-demo-dev-oncall-template`
- `rule_group_name` - `acme-demo-dev-oncall`

## Destroy / cost

Free on self-managed Grafana and on Grafana Cloud within plan limits. `terraform destroy` deletes the rule group, template, contact point and the folder created by this root.

Back to the module: [../../README.md](../../README.md)
