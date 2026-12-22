# grafana/folder-dashboard

Grafana folder titled `<name_prefix>-<environment>-<folder_suffix>` holding one dashboard per entry in `dashboards`.

## What it creates

| Resource | Purpose |
|---|---|
| `grafana_folder` | Folder that groups dashboards and alert rules; its UID is the input for `grafana/alerting`. |
| `grafana_dashboard` | One dashboard per entry in `dashboards` (key: dashboard name, value: dashboard JSON document), with `overwrite = true` so Terraform owns the saved version. |

Dashboards are plain JSON so they can be exported from the Grafana UI (Dashboard settings -> JSON Model), reviewed like code and stored next to the root. Keep `uid` inside the JSON stable so panels and alert rules that link to the dashboard keep working; omit it to let Grafana generate one. `overwrite = true` means manual edits in the UI are replaced on the next apply; treat the JSON in version control as the source of truth.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the folder title. |
| `folder_suffix` | `string` | `"dashboards"` | Suffix appended to the folder title. |
| `title` | `string` | `null` | Explicit folder title; null derives the default. |
| `dashboards` | `map(string)` | `{}` | Dashboard key to dashboard JSON document. |

## Outputs

| Name | Description |
|---|---|
| `folder_uid` | UID of the folder. |
| `folder_title` | Title of the folder. |
| `dashboard_uids` | Map of dashboard key to dashboard UID. |

## Usage

```hcl
module "dashboards" {
  source = "./modules/folder-dashboard"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-observability"

  dashboards = {
    platform-overview = file("${path.module}/dashboards/platform-overview.json")
  }
}
```

`file()` reads the JSON at plan time; the file path is relative to the root module, hence `${path.module}`. Removing a key from `dashboards` deletes that dashboard from Grafana on the next apply.

## Cost and cleanup

Free on self-managed Grafana and on Grafana Cloud within plan limits. `terraform destroy` deletes the folder and every dashboard in it; export anything worth keeping before destroying.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
