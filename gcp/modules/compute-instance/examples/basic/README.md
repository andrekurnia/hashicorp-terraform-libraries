# gcp/compute-instance - basic example

Creates a VPC with one `app` subnet and a private Debian 12 instance `acme-demo-dev-app` in `us-central1-a`. The instance has no external IP; Cloud NAT provides outbound internet and the VPC firewall allows SSH only through IAP.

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
gcloud compute instances describe "$(terraform output -raw instance_name)" \
  --zone us-central1-a \
  --format='yaml(name,machineType.basename(),networkInterfaces[0].networkIP,networkInterfaces[0].accessConfigs,shieldedInstanceConfig,metadata)'
gcloud compute ssh "$(terraform output -raw instance_name)" --zone us-central1-a --tunnel-through-iap --command "hostname && curl -s -o /dev/null -w '%{http_code}\n' https://example.com"
```

Expected outputs:

- `network_name` - `acme-demo-dev-vpc`
- `subnet_self_link` - self link of `acme-demo-dev-app`
- `instance_name` - `acme-demo-dev-app`
- `internal_ip` - an address in `10.10.1.0/24`
- `instance_id` / `self_link` - identifiers of the instance

The describe output shows `accessConfigs` missing (no public IP) and `enable-oslogin: "TRUE"`. The SSH command prints the hostname and `200`, proving outbound access works through Cloud NAT.

## Destroy / cost

The instance bills per second while running and its pd-balanced disk bills per GiB-month; Cloud NAT from the network adds an hourly charge. Deletion protection blocks `terraform destroy`; disable it first:

```bash
terraform apply -var="deletion_protection=false"
terraform destroy
```
