# grafana/data-source

Registers one Grafana data source named `<name_prefix>-<environment>-<datasource_suffix>` with proxy access and JSON settings.

## What it creates

| Resource | Purpose |
|---|---|
| `grafana_data_source` | Data source with `type` (prometheus, loki, tempo, influxdb, graphite, postgres, mysql), `url`, `access_mode` (`proxy` default), `is_default` and `json_data_encoded = jsonencode(var.json_data)`. |

Credentials for the data source itself (database passwords, API keys) are not accepted as module inputs on purpose. Configure them once in the Grafana UI or pass them through `json_data` only if they are non-secret settings; secret values would otherwise end up in Terraform state. The provider needs an organisation Admin service account token.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the name. |
| `datasource_suffix` | `string` | `"prometheus"` | Suffix appended to the name. |
| `type` | `string` | n/a | Grafana data source type identifier. |
| `url` | `string` | n/a | URL reachable from the Grafana server. |
| `access_mode` | `string` | `"proxy"` | One of `proxy`, `browser`. |
| `json_data` | `map(string)` | `{}` | Flat map of data source JSON settings. |
| `is_default` | `bool` | `false` | Make this the default data source. |

## Outputs

| Name | Description |
|---|---|
| `datasource_uid` | Grafana UID used by dashboards and alert rules. |
| `datasource_name` | Display name. |
| `datasource_type` | Type identifier. |
| `datasource_url` | Configured URL. |

## Usage

```hcl
module "prometheus" {
  source = "./modules/data-source"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-observability"

  type = "prometheus"
  url  = "http://prometheus.monitoring.svc:9090"
  json_data = {
    httpMethod   = "POST"
    timeInterval = "15s"
  }
}
```

`url` must be reachable from the Grafana server, not from your laptop. Kubernetes service DNS names only resolve inside the cluster; set `access_mode = "browser"` for URLs that must be reached by the user's browser.

## Cost and cleanup

Data sources themselves are free; the Grafana instance and the monitoring backend cost money. `terraform destroy` removes the data source; dashboards and alert rules that reference its UID by name keep working until they query the now-missing data source.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
