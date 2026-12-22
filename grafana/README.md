# grafana

Reusable Terraform modules, runnable examples and a provider guide for Grafana as code: data sources, folders, dashboards and alerting (`grafana/grafana ~> 3.0`).

## What it manages

| Area | Modules |
|---|---|
| Data sources | One data source per module with proxy access and encoded JSON settings. |
| Dashboards | Folder plus one `grafana_dashboard` per entry in a map of JSON documents. |
| Alerting | Email contact point, message template and one rule group with a threshold expression. |

The `examples/observability-stack` root wires a Prometheus data source, a dashboard folder and an alert rule together.

Provider version note: this pack pins `~> 3.0`, which uses `json_data_encoded` and `grafana_rule_group` (Grafana-managed alerting). The legacy `json_data` attribute and dashboard permissions moved between 2.x and 3.x; if you need an older Grafana server check the compatibility table in the provider registry before upgrading with `terraform init -upgrade`.

## Authentication

The provider authenticates with a Grafana service account token (or an API key on older servers); never use an admin username and password in Terraform.

- **Local development:** keep `grafana_url` and `grafana_auth` in variables marked `sensitive = true`, and supply `grafana_auth` from an environment variable (`export TF_VAR_grafana_auth="glsa_..."`) rather than a committed tfvars file.
- **CI / GitHub Actions:** store the token as an encrypted secret; for Grafana Cloud or self-managed instances that support it, prefer a short-lived token minted per pipeline. Mask it in logs.
- **Least privilege:** create a dedicated service account per pipeline with the `Admin` role (data sources, folders and alert rules require it in the open-source API), or `Editor` if it only writes dashboards. Rotate tokens on a schedule.
- **Terraform state contains the token reference, not the token**, as long as `grafana_auth` stays a variable; screen recordings and CI logs are the leak path to watch.

## URL, naming and conventions

- The provider block lives at the root: `provider "grafana" { url = var.grafana_url, auth = var.grafana_auth }`. Modules never configure a provider.
- Data source names default to `<name_prefix>-<environment>-<datasource_suffix>`; folders are titled `<name_prefix>-<environment>-<folder_suffix>`; alert objects are named `<name_prefix>-<environment>-<alert_suffix>`.
- Alert rules are labelled `project`, `environment` and `managed_by = "terraform"`, plus any `labels`.
- Dashboard JSON lives in version control (`dashboards/*.json`). Keep the `uid` stable inside the JSON; `${datasource_uid}` placeholders are replaced at plan time with the real UID from the data-source module.
- Data source credentials (database passwords, API keys) are deliberately not module inputs; configure them in the Grafana UI or through a secrets-managed process so they never land in state.

## Modules

| Module | Purpose | README |
|---|---|---|
| `data-source` | One Grafana data source with proxy access and JSON settings. | [modules/data-source](modules/data-source/README.md) |
| `folder-dashboard` | Folder plus dashboards from a map of JSON documents. | [modules/folder-dashboard](modules/folder-dashboard/README.md) |
| `alerting` | Email contact point, message template and one alert rule group. | [modules/alerting](modules/alerting/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `data-source` basic | Register a Prometheus data source. | [modules/data-source/examples/basic](modules/data-source/examples/basic/README.md) |
| `folder-dashboard` basic | Folder plus one dashboard from `dashboard.json`. | [modules/folder-dashboard/examples/basic](modules/folder-dashboard/examples/basic/README.md) |
| `alerting` basic | Folder via sibling module plus contact point, template and rule group. | [modules/alerting/examples/basic](modules/alerting/examples/basic/README.md) |
| `observability-stack` | Data source + dashboard + alert rule in one root. | [examples/observability-stack](examples/observability-stack/README.md) |

## Before you apply

- [ ] `grafana_auth` is a real service account token, not `changeme`; confirm with `curl -s -H "Authorization: Bearer $TF_VAR_grafana_auth" "$GRAFANA_URL/api/org"`.
- [ ] `grafana_url` is reachable from where Terraform runs and has no trailing slash path.
- [ ] The data source `url` is reachable from the Grafana server, not from your laptop (Kubernetes DNS names only resolve in-cluster).
- [ ] `datasource_uid` values match the data sources actually registered; generated UIDs are unique per Grafana instance, so a fresh instance gives different UIDs than the examples.
- [ ] Dashboards you are about to manage are not also edited in the UI by others: `overwrite = true` replaces manual edits on the next apply.
- [ ] Alert rule changes are reviewed; a rule that fires during your maintenance window pages real people.
- [ ] Remote state configured; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: Grafana Cloud plans gate dashboards, alert rules and retention.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. Any state backend works; see [terraform-core/backend.tf.example](../terraform-core/backend.tf.example).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `401 Unauthorized` or `invalid API key` | Wrong or expired `grafana_auth`, or token from another instance. | Create a new service account token in Grafana and export it as `TF_VAR_grafana_auth`. |
| `403 Forbidden` on data sources or folders | Service account lacks the Admin role. | Assign the `Admin` role to the service account, or scope down the root. |
| `connection refused` or timeout | `grafana_url` wrong, or Grafana not reachable from the Terraform host. | Check the URL in a browser or with `curl`; use the public URL or a port-forward. |
| Dashboard panels show "Datasource not found" | `${datasource_uid}` placeholder not replaced, or the data source is in another stack. | Reference `module.data_source.datasource_uid` and confirm the UID exists with the API. |
| `A dashboard with the same uid already exists` | Existing dashboard was created outside Terraform and `overwrite` did not apply. | Delete the manual dashboard or import it with `terraform import`, then re-apply. |
| Rule saves but never fires | Query returns no series, or `for_duration` is longer than the data window. | Check Explore for the expression, lower `for_duration`, verify `threshold_value` against real values. |
| `jsondecode` validation error on dashboards | Dashboard file is not valid JSON (trailing comma, comment). | Run `jq . dashboards/<file>.json` and fix the JSON. |
| Alert notifications never arrive | No notification policy routes to the contact point. | Add a policy in Alerting -> Notification policies that matches the `environment` label. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`). Keep the standard `project`, `environment`, `name_prefix` inputs.
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [observability-stack](examples/observability-stack/README.md) does.
- For the Prometheus or Grafana install itself use [helm](../helm/README.md) or [kubernetes](../kubernetes/README.md); for edge metrics use [cloudflare](../cloudflare/README.md).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
