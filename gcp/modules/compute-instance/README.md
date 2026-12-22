# gcp/compute-instance

Hardened Compute Engine instance with no external IP, OS Login, Shielded VM, Debian 12 and an optional dedicated service account.

## What it creates

| Resource | Purpose |
|---|---|
| `google_compute_instance` | Instance `<name_prefix>-<environment>-<instance_suffix>` in `zone` on the given subnetwork: no `access_config` (private IP only), OS Login enabled in metadata, Shielded VM (secure boot, vTPM, integrity monitoring), pd-balanced boot disk from `debian-cloud/debian-12`, optional attached service account and deletion protection. |

Minimum provider version: `hashicorp/google ~> 6.0`. Private Google access on the subnet (enabled by the `vpc-network` module) plus Cloud NAT lets the instance reach package mirrors without a public address. SSH goes through IAP TCP forwarding using the firewall rule created by the network module.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived instance name. |
| `instance_suffix` | `string` | `"app"` | Suffix distinguishing instances sharing a prefix. |
| `zone` | `string` | `"us-central1-a"` | Zone of the instance. |
| `machine_type` | `string` | `"e2-micro"` | Machine type. |
| `subnet` | `string` | n/a | Subnetwork self link. |
| `service_account_email` | `string` | `null` | Attached service account email. |
| `enable_os_login` | `bool` | `true` | Enable OS Login via metadata. |
| `deletion_protection` | `bool` | `true` | Block accidental deletion. |
| `image_project` | `string` | `"debian-cloud"` | Image project. |
| `image_family` | `string` | `"debian-12"` | Image family. |
| `boot_disk_size_gb` | `number` | `20` | Boot disk size in GiB. |
| `boot_disk_type` | `string` | `"pd-balanced"` | Boot disk type. |
| `labels` | `map(string)` | `{}` | Extra labels; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `instance_id` | ID of the instance. |
| `instance_name` | Name of the instance. |
| `self_link` | Self link of the instance. |
| `internal_ip` | Internal IP address. |

## Usage

```hcl
module "vm" {
  source = "./modules/compute-instance"

  project               = "acme-payments-prod"
  environment           = "prod"
  name_prefix           = "acme-payments"
  zone                  = "europe-west1-b"
  subnet                = module.vpc.subnet_self_links["app"]
  service_account_email = module.app_sa.service_account_email
}
```

Connect with IAP (no public IP needed):

```bash
gcloud compute ssh <instance_name> --zone <zone> --tunnel-through-iap
```

Callers need `roles/iam.serviceAccountUser` on the attached service account and `roles/compute.osLogin` (or OS Admin Login) on the project for OS Login.

## Cost and cleanup

Billed per second while running (machine type plus boot disk); e2-micro is in the free tier in some regions with limits, but treat it as billable. `terraform destroy` fails while `deletion_protection = true`: apply with `deletion_protection = false` first, then destroy.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
