# gcp/cloud-sql

Private Cloud SQL for PostgreSQL instance with automated backups, point-in-time recovery, IAM database authentication enabled and a dedicated internal IP range peered to your VPC.

## What it creates

| Resource | Purpose |
|---|---|
| `google_compute_global_address` | Internal range `<name>-private-ip` reserved for private service access. |
| `google_service_networking_connection` | Peers the VPC to `servicenetworking.googleapis.com` using that range. |
| `google_sql_database_instance` | PostgreSQL instance `<name_prefix>-<environment>-<db_suffix>` with `ipv4_enabled = false` (private IP only), SSD storage with autoresize, daily backups with PITR and `cloudsql.iam_authentication = on`. |
| `google_sql_database` | Application database `db_name` inside the instance. |

Minimum provider version: `hashicorp/google ~> 6.0`. No database password is created: the module enables Cloud SQL IAM database authentication, so users are created as IAM principals (`gcloud sql users create <email> --instance=<instance> --instance-type=CLOUD_SQL_INSTANCE --type=CLOUD_IAM_USER`) and authenticate with short-lived tokens. The `postgres` admin user still uses a password if you need it; set it interactively with `gcloud sql users set-password`.

The Service Networking API must be enabled before apply: `gcloud services enable servicenetworking.googleapis.com sqladmin.googleapis.com`. Only one private service connection per VPC is allowed; if another stack already created one for that VPC, do not create a second.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived instance name. |
| `db_suffix` | `string` | `"pg"` | Suffix distinguishing instances sharing a prefix. |
| `region` | `string` | `"us-central1"` | Region for the instance and IP range. |
| `database_version` | `string` | `"POSTGRES_16"` | Engine version. |
| `tier` | `string` | `"db-f1-micro"` | Machine tier. |
| `disk_size_gb` | `number` | `20` | Initial SSD size. |
| `multi_az` | `bool` | `false` | Regional high availability. |
| `backup_retention_days` | `number` | `7` | Automated backups retained. |
| `deletion_protection` | `bool` | `true` | Block accidental deletion. |
| `db_name` | `string` | `"app"` | Application database name. |
| `network` | `string` | n/a | VPC network self link. |
| `private_ip_prefix_length` | `number` | `16` | Reserved internal range size (16-24). |
| `labels` | `map(string)` | `{}` | Extra labels; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `instance_name` | Name of the instance. |
| `instance_self_link` | Self link of the instance. |
| `connection_name` | Connection name for Cloud SQL connectors. |
| `private_ip_address` | Private IP address inside the VPC. |
| `database_name` | Name of the application database. |

## Usage

```hcl
module "db" {
  source = "./modules/cloud-sql"

  project     = "acme-payments-prod"
  environment = "prod"
  name_prefix = "acme-payments"
  region      = "europe-west1"
  tier        = "db-custom-2-7680"
  multi_az    = true
  network     = module.vpc.network_self_link
}
```

Connect from a VM or GKE workload with the Cloud SQL Auth Proxy or a language connector using `connection_name`; both bring IAM authentication and TLS.

## Cost and cleanup

Billed per hour for the instance tier plus SSD storage, backups and the peering range (the range is free). Multi-AZ doubles the instance cost. Destroy fails while `deletion_protection = true`: apply with `deletion_protection = false` first. Deleting the instance does not delete the reserved range or the service networking connection, which block VPC deletion until removed.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
