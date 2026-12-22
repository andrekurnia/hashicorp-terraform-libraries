# gcp/vpc-network

Custom-mode VPC with mapped subnets, IAP-only SSH ingress, internal ingress, Cloud NAT and flow logs.

## What it creates

| Resource | Purpose |
|---|---|
| `google_compute_network` | Custom-mode VPC `<name_prefix>-<environment>-vpc` (`auto_create_subnetworks = false`). |
| `google_compute_subnetwork` | One subnet per entry of `subnets` with private Google access and 5-second flow logs by default. |
| `google_compute_firewall` (`allow_iap_ssh`) | TCP 22 from `35.235.240.0/20` only, so VMs need no public IP. |
| `google_compute_firewall` (`allow_internal`) | TCP and ICMP between the VPC's own subnet ranges. |
| `google_compute_router` + `google_compute_router_nat` | Cloud NAT with automatic IP allocation and error-only logging, so private instances can reach the internet for updates. |

Minimum provider version: `hashicorp/google ~> 6.0`. There is no default allow-all ingress rule; anything not listed is denied by Google's implied deny rule at priority 65535.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for VPC, subnet, router and NAT names. |
| `region` | `string` | `"us-central1"` | Default region. |
| `routing_mode` | `string` | `"REGIONAL"` | `REGIONAL` or `GLOBAL` dynamic routing. |
| `subnets` | `map(object)` | n/a | Subnets keyed by short name: `cidr_range`, optional `region`, `private_ip_google_access` (default `true`), `enable_flow_logs` (default `true`). |
| `allow_iap_ssh` | `bool` | `true` | Allow TCP 22 from IAP. |
| `allow_internal` | `bool` | `true` | Allow TCP and ICMP between subnets. |
| `labels` | `map(string)` | `{}` | Extra labels; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `network_id` | ID of the VPC. |
| `network_name` | Name of the VPC. |
| `network_self_link` | Self link of the VPC. |
| `subnet_self_links` | Map of subnet key to subnetwork self link. |
| `router_name` | Name of the Cloud Router. |
| `nat_name` | Name of the Cloud NAT gateway. |

## Usage

```hcl
module "vpc" {
  source = "./modules/vpc-network"

  project     = "acme-payments-prod"
  environment = "prod"
  name_prefix = "acme-payments"
  region      = "europe-west1"

  subnets = {
    app  = { cidr_range = "10.10.1.0/24" }
    data = { cidr_range = "10.10.2.0/24" }
  }
}
```

SSH to a VM without a public IP uses IAP TCP forwarding:

```bash
gcloud compute ssh <instance> --zone <zone> --tunnel-through-iap
```

## Cost and cleanup

VPCs, subnets, firewall rules and routers are free. Cloud NAT bills per NAT gateway-hour plus data processed; flow logs bill for Logging ingestion (sampled at 0.5, five-second aggregation). `terraform destroy` removes the NAT, router, firewall rules, subnets and VPC; delete instances and private service connections that still reference the VPC first.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
