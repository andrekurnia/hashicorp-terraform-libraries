# gcp/service-account

Dedicated, keyless service account with project IAM role bindings and Workload Identity impersonation grants.

## What it creates

| Resource | Purpose |
|---|---|
| `google_service_account` | Service account `<name_prefix>-<environment>-<account_suffix>` in `var.project`. |
| `google_project_iam_member` | One project-level role binding per entry of `roles`. |
| `google_service_account_iam_member` | One `roles/iam.workloadIdentityUser` binding per entry of `workload_identity_members`, letting GKE service accounts or workload identity pool principals impersonate it without keys. |

Minimum provider version: `hashicorp/google ~> 6.0`. This module never creates service account keys. Use attached service accounts on GCE/GKE, Workload Identity Federation for external workloads (GitHub Actions, GitLab), or short-lived impersonation (`gcloud auth print-access-token --impersonate-service-account=<email>`) so no downloadable credential exists.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived account ID. |
| `account_suffix` | `string` | `"app"` | Suffix distinguishing accounts sharing a prefix. |
| `display_name` | `string` | `null` | Human-friendly name. |
| `description` | `string` | `"Dedicated service account managed by Terraform"` | Description shown in IAM. |
| `roles` | `list(string)` | `[]` | Project-level predefined roles, for example `roles/logging.logWriter`. |
| `workload_identity_members` | `list(string)` | `[]` | Principals granted `roles/iam.workloadIdentityUser`. |

## Outputs

| Name | Description |
|---|---|
| `service_account_id` | Account ID (short name). |
| `service_account_email` | Email address. |
| `service_account_resource_name` | Fully qualified resource name. |
| `iam_member` | `serviceAccount:<email>` member string. |

## Usage

```hcl
module "app_sa" {
  source = "./modules/service-account"

  project        = "acme-payments-prod"
  environment    = "prod"
  name_prefix    = "acme-payments"
  account_suffix = "app"
  roles          = ["roles/logging.logWriter", "roles/monitoring.metricWriter"]
}
```

Attach it to a VM with `service_account_email = module.app_sa.service_account_email` (see the `compute-instance` module) and grant application-specific roles separately instead of `roles/editor` or `roles/owner`.

## Cost and cleanup

Service accounts and IAM bindings are free. `terraform destroy` removes the bindings, impersonation grants and the account. Workloads still using the account fail authentication until they are pointed at a replacement, so switch consumers first.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
