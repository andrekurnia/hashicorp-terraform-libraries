# gcp/private-vm-stack - private VM stack example

Composes the `vpc-network`, `service-account` and `compute-instance` modules into one root: a custom-mode VPC with an `app` subnet, Cloud NAT and IAP-only SSH, a dedicated service account with only logging and monitoring writer roles, and a private Debian 12 instance `acme-demo-dev-app` attached to it.

## What it creates

| Layer | Resources |
|---|---|
| Network | VPC `acme-demo-dev-vpc`, subnet `acme-demo-dev-app` `10.10.1.0/24`, Cloud Router and Cloud NAT, IAP SSH and internal firewall rules. |
| Identity | Service account `acme-demo-dev-app` with `roles/logging.logWriter` and `roles/monitoring.metricWriter`. |
| Compute | Private instance `acme-demo-dev-app` (`e2-micro`, no external IP, OS Login, Shielded VM, deletion protection). |

## Run it

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# set project to your own project ID
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gcloud compute instances describe "$(terraform output -raw instance_name)" --zone us-central1-a \
  --format='yaml(name,machineType.basename(),networkInterfaces[0].networkIP,networkInterfaces[0].accessConfigs,serviceAccounts[].email,shieldedInstanceConfig)'
gcloud compute ssh "$(terraform output -raw instance_name)" --zone us-central1-a --tunnel-through-iap \
  --command "hostname && curl -s -o /dev/null -w '%{http_code}\n' https://example.com"
```

Expected outputs:

- `network_name` - `acme-demo-dev-vpc`
- `subnet_self_link` - self link of `acme-demo-dev-app`
- `service_account_email` - `acme-demo-dev-app@<project>.iam.gserviceaccount.com`
- `instance_name` - `acme-demo-dev-app`
- `internal_ip` - an address in `10.10.1.0/24`
- `instance_self_link` - self link of the instance

The describe output shows no `accessConfigs` entry (no public IP), the dedicated service account attached, and OS Login enabled. The SSH command prints the hostname and `200`; outbound HTTPS works through Cloud NAT.

## Destroy / cost

Cost drivers: the instance (per second), its pd-balanced disk, Cloud NAT (hourly plus data) and flow log ingestion. Deletion protection blocks `terraform destroy`; disable it first:

```bash
terraform apply -var="deletion_protection=false"
terraform destroy
```

See [M1.3](../../../use-cases/mid/M1.3-gcp-private-vm-stack.md) for the guided walkthrough.
