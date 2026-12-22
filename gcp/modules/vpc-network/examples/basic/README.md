# gcp/vpc-network - basic example

Creates a custom-mode VPC `acme-demo-dev-vpc` in `us-central1` with an `app` subnet (`10.10.1.0/24`) and a `data` subnet (`10.10.2.0/24`), Cloud NAT, flow logs, IAP-only SSH ingress and internal ingress between the two subnets.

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
gcloud compute networks describe "$(terraform output -raw network_name)" \
  --format='yaml(name,autoCreateSubnetworks,routingConfig)'
gcloud compute networks subnets list --filter="network=$(terraform output -raw network_name)" \
  --format='table(name,region,ipCidrRange,privateIpGoogleAccess,enableFlowLogs)'
gcloud compute routers describe "$(terraform output -raw router_name)" --region us-central1 \
  --format='value(nats[].name)'
gcloud compute firewall-rules list --filter="network=$(terraform output -raw network_name)" \
  --format='table(name,direction,priority,sourceRanges.list(),allowed[].map().firewall_rule().list())'
```

Expected outputs:

- `network_name` - `acme-demo-dev-vpc`
- `network_id` - `projects/example-project/global/networks/acme-demo-dev-vpc`
- `network_self_link` - `https://www.googleapis.com/compute/v1/projects/example-project/global/networks/acme-demo-dev-vpc`
- `subnet_self_links` - map with keys `app` and `data`
- `router_name` - `acme-demo-dev-router`
- `nat_name` - `acme-demo-dev-vpc-nat`

The firewall list shows exactly two rules: `allow-iap-ssh` (priority 1000, source `35.235.240.0/20`, tcp:22) and `allow-internal` (priority 2000, sources `10.10.1.0/24` and `10.10.2.0/24`).

## Destroy / cost

The network itself is free; Cloud NAT bills per hour and per GiB processed and flow logs bill for Logging ingestion. `terraform destroy` removes the NAT, router, firewall rules, subnets and VPC. Delete VMs and private service connections that reference the VPC first.
