# gcp

Reusable Terraform modules, runnable examples and a provider guide for Google Cloud (`hashicorp/google ~> 6.0`).

## What it manages

| Area | Modules |
|---|---|
| Storage | Private, versioned, public-access-prevented Cloud Storage bucket with optional CMEK. |
| Network | Custom-mode VPC with mapped subnets, private Google access, flow logs, IAP-only SSH, internal ingress and Cloud NAT; standalone VPC firewall rule sets from a keyed map with an IAP-only SSH default. |
| Identity | Dedicated keyless service account with project roles and Workload Identity impersonation grants. |
| Compute | Hardened private Compute Engine instance with OS Login, Shielded VM and an attached service account. |
| Data | Private Cloud SQL for PostgreSQL with backups, PITR, IAM database authentication and a dedicated private IP range. |

The `examples/private-vm-stack` root composes the network, service account and compute modules into one private stack.

Provider version note: this pack pins `~> 6.0`. Newer majors (7.x, 8.x) exist and include breaking schema changes; upgrade one major at a time with `terraform init -upgrade` and `terraform validate` on every root after reading the provider upgrade guide.

## Authentication

Never create or download service account JSON keys. Pick one of these short-lived sources:

- **Local development:** Application Default Credentials via `gcloud auth application-default login` (optionally `gcloud config set project <PROJECT_ID>`).
- **CI / GitHub Actions:** Workload Identity Federation with `google-github-actions/auth@v2` (`permissions: id-token: write`, `workload_identity_provider`, `service_account`). Grant external identities the `roles/iam.workloadIdentityUser` role on a deploy service account; this mapping can also be created by the `service-account` module through `workload_identity_members`. No keys exist.
- **GCP-hosted workloads:** attached service accounts (GCE, GKE Workload Identity, Cloud Run) referenced through `service_account_email`.

When a deploy service account impersonates itself across projects, grant it the needed roles at the target project rather than granting `roles/owner` at the organization.

## Region, zone and naming conventions

- The variable named `project` holds the GCP **project ID** (for example `acme-payments-prod`). It is also written to the `project` label.
- Region and zone are root variables (`us-central1`, `us-central1-a`); modules never hardcode a location. Keep the instance zone inside the subnet region.
- Names derive from `name_prefix` and `environment`: VPC `<name_prefix>-<environment>-vpc`, subnet `<name_prefix>-<environment>-<key>`, instance `<name_prefix>-<environment>-<suffix>`. Bucket names are globally unique: keep an organisation hint in `name_prefix`.
- Every labelable resource gets `project`, `environment`, `managed_by = "terraform"`. Pass `labels` to add or override keys.

## Modules

| Module | Purpose | README |
|---|---|---|
| `gcs-bucket` | Private bucket: uniform access, enforced public access prevention, versioning, optional CMEK. | [modules/gcs-bucket](modules/gcs-bucket/README.md) |
| `vpc-network` | VPC, subnets, IAP SSH and internal firewalls, Cloud Router and NAT, flow logs. | [modules/vpc-network](modules/vpc-network/README.md) |
| `firewall-rules` | Keyed INGRESS/EGRESS firewall rules (allow or deny) on an existing network, plus IAP-only SSH rule. | [modules/firewall-rules](modules/firewall-rules/README.md) |
| `service-account` | Dedicated service account, project role bindings, Workload Identity grants. | [modules/service-account](modules/service-account/README.md) |
| `compute-instance` | Private Debian 12 instance, OS Login, Shielded VM, optional service account. | [modules/compute-instance](modules/compute-instance/README.md) |
| `cloud-sql` | Private PostgreSQL, backups and PITR, IAM auth, private service access range. | [modules/cloud-sql](modules/cloud-sql/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `gcs-bucket` basic | Private versioned bucket in `US`. | [modules/gcs-bucket/examples/basic](modules/gcs-bucket/examples/basic/README.md) |
| `vpc-network` basic | VPC with `app` and `data` subnets, NAT and firewalls. | [modules/vpc-network/examples/basic](modules/vpc-network/examples/basic/README.md) |
| `firewall-rules` basic | Web allow rule and admin egress deny on the default network. | [modules/firewall-rules/examples/basic](modules/firewall-rules/examples/basic/README.md) |
| `service-account` basic | Keyless service account with one logging role. | [modules/service-account/examples/basic](modules/service-account/examples/basic/README.md) |
| `compute-instance` basic | VPC plus a private instance reachable through IAP. | [modules/compute-instance/examples/basic](modules/compute-instance/examples/basic/README.md) |
| `cloud-sql` basic | VPC plus a private PostgreSQL instance. | [modules/cloud-sql/examples/basic](modules/cloud-sql/examples/basic/README.md) |
| `private-vm-stack` | VPC + service account + private instance in one root. | [examples/private-vm-stack](examples/private-vm-stack/README.md) |

## Before you apply

- [ ] `gcloud config get-value project` (or `GOOGLE_PROJECT`) is the intended project and ADC is current: `gcloud auth application-default print-access-token > /dev/null`.
- [ ] Required APIs are enabled in the project: `compute.googleapis.com`, `iam.googleapis.com`, `storage.googleapis.com`, plus `sqladmin.googleapis.com` and `servicenetworking.googleapis.com` for Cloud SQL.
- [ ] Billing is enabled on the project; Compute Engine refuses to start instances without it.
- [ ] Region/zone match your subnet region and offer the chosen machine types.
- [ ] `name_prefix` is unique enough for the globally named bucket.
- [ ] Remote state configured for shared environments; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: instances, NAT and SQL bill hourly; deletion protection must be disabled before destroy.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `403 Forbidden ... compute.instances.create` or `SERVICE_DISABLED` | API not enabled or identity lacks roles. | `gcloud services enable <api>`; grant `roles/compute.admin` (or narrower) on the project. |
| `Billing account ... not enabled` | Project has no active billing. | Link a billing account; Compute Engine requires it. |
| `googleapi: Error 409: The resource ... already exists` on bucket | Bucket names are globally unique. | Change `name_prefix`. |
| `Error 409 ... servicenetworking` / connection already exists | A private service connection already exists for this VPC. | Reuse the existing connection instead of creating a second one. |
| `Invalid value for field 'resource.zone'` | Zone not in the subnet's region or typo. | Keep `zone` inside `region`, for example `europe-west1-b` for `europe-west1`. |
| `instance is protected against deletion` | `deletion_protection = true`. | Apply with `deletion_protection = false`, then destroy. |
| `Permission 'iam.serviceAccounts.actAs' denied` | Missing `roles/iam.serviceAccountUser` on the attached account. | Grant it to the caller or the deploy identity. |
| `gcloud compute ssh` hangs through IAP | Missing IAP firewall rule or `roles/iap.tunnelResourceAccessor`. | Use the `vpc-network` module (adds the rule) and grant the IAP role. |
| Storage bucket delete fails `bucket not empty` | Objects or noncurrent versions remain. | `gcloud storage rm --recursive gs://<bucket>/**` then destroy. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`), keeping `project` as the GCP project ID and `labels` for tagging.
- Add `tests/<name>.tftest.hcl` with `mock_provider "google" {}` for plan-time behaviour and variable validation; `terraform test` runs them without credentials (see `modules/firewall-rules/tests/` for an example).
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [private-vm-stack](examples/private-vm-stack/README.md) does.
- For GKE, Cloud Run or shared VPC, add dedicated modules instead of enlarging the existing ones.
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
