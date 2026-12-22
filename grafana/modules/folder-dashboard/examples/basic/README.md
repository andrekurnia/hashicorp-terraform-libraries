# grafana/folder-dashboard - basic example

Creates folder `acme-demo-dev-dashboards` and one dashboard, "Demo Service Overview", loaded from `dashboard.json` with the Prometheus data source UID substituted at plan time.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set grafana_url and grafana_auth, and datasource_uid to an existing Prometheus data source
terraform init
terraform plan
terraform apply
```

What you should see: 2 resources added (folder, dashboard). The dashboard JSON has `uid = acme-demo-overview`; re-running apply updates the same dashboard instead of creating a duplicate.

## Verify

```bash
curl -s -H "Authorization: Bearer <service-account-token>" \
  "<grafana_url>/api/search?type=dash-db&folderUIDs=$(terraform output -raw folder_uid)"
terraform output -json dashboard_uids
```

Or open Grafana -> Dashboards -> folder `acme-demo-dev-dashboards` and select "Demo Service Overview". The panels show "Targets up" for the data source you supplied.

Expected outputs:

- `folder_title` - `acme-demo-dev-dashboards`
- `folder_uid` - generated folder UID
- `dashboard_uids` - map such as `{ "overview" = "acme-demo-overview" }`

## Destroy / cost

Free on self-managed Grafana and on Grafana Cloud within plan limits. `terraform destroy` deletes the folder and the dashboard. Manual edits in the UI are overwritten on the next apply because the module sets `overwrite = true`.

Back to the module: [../../README.md](../../README.md)
