# grafana/alerting

Email contact point, message template and one Grafana-managed alert rule named `<name_prefix>-<environment>-<alert_suffix>` in an existing folder.

## What it creates

| Resource | Purpose |
|---|---|
| `grafana_contact_point` | Email contact point `<name>` with recipients from `email_addresses`. |
| `grafana_message_template` | Template `<name>-template` that renders status, alert name and summary. |
| `grafana_rule_group` | One rule group `<name>` with a single rule: query `A` (`query_expression` on `datasource_uid`) and threshold expression `B` (`gt` `threshold_value`), firing after `for_duration`. |

The query data block is shaped for Prometheus-style data sources (PromQL in `query_expression`). The rule records `NoData` as `NoData` and query errors as `Error` so a broken data source never silently looks healthy. Grafana manages the evaluation; this module does not configure a notification policy that routes to the contact point, so attach the contact point in Alerting -> Notification policies or add a `grafana_notification_policy` resource in your own root.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier (also a label). |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive names. |
| `alert_suffix` | `string` | `"oncall"` | Suffix appended to names. |
| `folder_uid` | `string` | n/a | Folder that holds the rule group. |
| `datasource_uid` | `string` | n/a | Prometheus data source UID. |
| `query_expression` | `string` | `"up == 0"` | PromQL expression evaluated by the rule. |
| `threshold_value` | `number` | `0` | Value the query result must exceed to fire. |
| `for_duration` | `string` | `"5m"` | Pending duration before firing (`30s`, `5m`, `1h`). |
| `interval_seconds` | `number` | `60` | Rule group evaluation interval (30-3600). |
| `email_addresses` | `list(string)` | n/a | Recipients for the email contact point. |
| `labels` | `map(string)` | `{}` | Extra labels on the alert rule. |

## Outputs

| Name | Description |
|---|---|
| `contact_point_name` | Name of the email contact point. |
| `message_template_name` | Name of the message template. |
| `rule_group_name` | Name of the alert rule group. |
| `folder_uid` | Folder that holds the rule group. |

## Usage

```hcl
module "alerting" {
  source = "./modules/alerting"

  project        = "acme"
  environment    = "prod"
  name_prefix    = "acme-observability"
  folder_uid     = module.dashboards.folder_uid
  datasource_uid = module.prometheus.datasource_uid

  query_expression = "up == 0"
  email_addresses  = ["oncall@example.com"]
}
```

The rule fires when `up == 0` returns a sample above `threshold_value = 0` for longer than `for_duration`.

## Cost and cleanup

Free on self-managed Grafana and on Grafana Cloud within plan limits (Grafana Cloud counts alert rules per plan). `terraform destroy` deletes the rule group, template and contact point; notification policies that referenced the contact point fail until they are updated.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
