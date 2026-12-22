# grafana/data-source - basic example

Registers data source `acme-demo-dev-prometheus` in a Grafana instance, pointing at an in-cluster Prometheus URL.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set grafana_url to your instance and grafana_auth to a service account token
terraform init
terraform plan
terraform apply
```

What you should see: 1 resource added. `grafana_auth` is sensitive, so the plan never prints it.

## Verify

```bash
UID_VALUE="$(terraform output -raw datasource_uid)"
curl -s -H "Authorization: Bearer <service-account-token>" \
  "<grafana_url>/api/datasources/uid/${UID_VALUE}" | head -c 400
```

Or open Connections -> Data sources in Grafana; the entry `acme-demo-dev-prometheus` is listed with type Prometheus.

Expected outputs:

- `datasource_uid` - generated UID, for example `acme-demo-prometheus-01`
- `datasource_name` - `acme-demo-dev-prometheus`
- `datasource_type` - `prometheus`
- `datasource_url` - `http://prometheus.monitoring.svc:9090`

Grafana creates the UID; Terraform only shows it. The data source only turns green in "Save and test" when `prometheus.monitoring.svc` actually resolves from the Grafana server.

## Destroy / cost

Free on self-managed Grafana and on Grafana Cloud free tier within limits. `terraform destroy` removes the data source; dashboards that reference its UID stop loading data until pointed at another data source.

Back to the module: [../../README.md](../../README.md)
