# grafana - observability stack example

Composes the three grafana modules into one observability-as-code root: a Prometheus data source, a folder with a "Platform Overview" dashboard wired to that data source's UID, and an email alert rule that fires when a target stays down for five minutes.

## Architecture

```text
Grafana instance (grafana_url)
  +-- data_source   acme-obs-dev-prometheus  (type prometheus, http://prometheus.monitoring.svc:9090)
  |     uid -----------+------------------------------+
  +-- dashboards    folder "acme-obs-dev-dashboards" |  (uid feeds alerting)
  |     dashboard "Platform Overview"  <-------------+  JSON placeholder replaced at plan time
  +-- alerting      contact point acme-obs-dev-oncall (email: oncall_email)
        template    acme-obs-dev-oncall-template
        rule group  acme-obs-dev-oncall in the dashboards folder, query "up == 0" > 0 for 5m
```

## Modules used

- [grafana/modules/data-source](../../modules/data-source/README.md)
- [grafana/modules/folder-dashboard](../../modules/folder-dashboard/README.md)
- [grafana/modules/alerting](../../modules/alerting/README.md)

## Code / files

- [main.tf](main.tf) - wires the three modules; substitutes `${datasource_uid}` in the dashboard JSON.
- [versions.tf](versions.tf) - Terraform and `grafana/grafana ~> 3.0` pins plus the provider block.
- [variables.tf](variables.tf) - inputs with validations; `grafana_auth` is sensitive.
- [outputs.tf](outputs.tf) - data source, folder, dashboard, contact point and rule group names.
- [dashboards/platform-overview.json](dashboards/platform-overview.json) - dashboard JSON with three panels.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set grafana_url and grafana_auth; adjust prometheus_url and oncall_email
terraform init
terraform plan
terraform apply
```

What you should see: 6 resources added (data source, folder, dashboard, contact point, message template, rule group).

## Verify

```bash
terraform output
```

- `datasource_uid` - generated UID of the Prometheus data source
- `folder_uid` - generated UID of the folder
- `folder_title` - `acme-obs-dev-dashboards`
- `dashboard_uids` - map such as `{ "platform-overview" = "acme-platform-overview" }`
- `contact_point_name` - `acme-obs-dev-oncall`
- `rule_group_name` - `acme-obs-dev-oncall`

In Grafana, open Dashboards -> `acme-obs-dev-dashboards` -> "Platform Overview": the "Targets up" panel shows data only when `prometheus.monitoring.svc` resolves from the Grafana server and exposes `up`. Alerting -> Alert rules shows `acme-obs-dev-oncall`; Alerting -> Contact points shows the email recipient.

## Destroy / cost

Self-managed Grafana is free and the Grafana Cloud free tier covers a few dashboards and alert rules; always check the current plan limits. `terraform destroy` deletes the data source, the folder and its dashboard, the contact point, the message template and the rule group.

## Read it

- [grafana/README.md](../../README.md)
- [use-cases/mid/M1.10-grafana-observability-as-code.md](../../../use-cases/mid/M1.10-grafana-observability-as-code.md)
