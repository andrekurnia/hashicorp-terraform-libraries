# 02 - State and backends

Terraform state maps configuration addresses to real objects. It contains resource attributes, sometimes secrets, and is the only place Terraform remembers what it manages. Treat it as production data.

## Local state is for learning only

Every example in this pack starts with local state (`terraform.tfstate` written next to the code) so you can run it immediately. Local state is not shared, not locked, and not backed up. Move to a remote backend before two people or two pipelines touch the same root.

## Remote backend checklist

| Requirement | S3 | Azure Storage | GCS |
|---|---|---|---|
| Storage | Versioned bucket | Versioned blob container | Bucket with versioning |
| Locking | DynamoDB table (native S3 locking is also available in Terraform 1.10+) | Built-in blob lease | Built-in object generation lock |
| Encryption | SSE-KMS (`encrypt = true`, `kms_key_id`) | Microsoft-managed or customer-managed key | CMEK or default encryption |
| Access | Least-privilege IAM role per environment | Entra ID role `Storage Blob Data Contributor` (`use_azuread_auth = true`) | Service account with `roles/storage.objectAdmin` on the bucket |
| Public access | Blocked | Disabled | Prevented (`public_access_prevention = "enforced"`) |

Ready-to-edit blocks live in [../backend.tf.example](../backend.tf.example). Provider folders carry their own variant: [aws/backend.tf.example](../../aws/backend.tf.example), [azure/backend.tf.example](../../azure/backend.tf.example), [gcp/backend.tf.example](../../gcp/backend.tf.example).

## Minimal backend configuration

Keep the backend block free of environment values and pass them at init time. This lets a single root run against different environments:

```hcl
terraform {
  backend "s3" {}
}
```

```bash
terraform init \
  -backend-config="bucket=<STATE_BUCKET_NAME>" \
  -backend-config="key=payments/prod/terraform.tfstate" \
  -backend-config="region=<AWS_REGION>" \
  -backend-config="dynamodb_table=<LOCK_TABLE_NAME>" \
  -backend-config="encrypt=true"
```

Commit the resulting `.terraform.lock.hcl` in a real root, and keep `-backend-config` values in CI variables or a non-secret `*.backend.hcl` file.

## Bootstrapping the backend

The backend cannot create itself. Bootstrap it once with local state using the [C1.6 remote state bootstrap use case](../../use-cases/common/C1.6-remote-state-backend-bootstrap.md) and the `state-backend` module in [aws/modules/state-backend](../../aws/modules/state-backend/README.md). Store that bootstrap state somewhere safe; you rarely need to change it again.

## Workspaces and state keys

With the S3 backend, workspaces are stored under `env:/<workspace>/<key>` inside the same bucket. A mis-selected workspace therefore points Terraform at a different state file. Per-environment roots avoid this class of mistake; see [03 - Workspaces vs per-env directories](03-workspaces-vs-per-env.md).

## Secrets in state

State stores resource attributes in clear text, including generated passwords and secret values. Prefer mechanisms where the secret never enters state:

- AWS RDS `manage_master_user_password = true` (Secrets Manager manages the password).
- Azure Key Vault stores secrets; Terraform manages the vault and access, not the secret values.
- GCP Cloud SQL with IAM database authentication.

When a secret must pass through Terraform, mark the variable and output `sensitive = true`, encrypt the backend, and restrict who can read the bucket.

## Operating the backend

- **Locking:** if a run dies mid-apply, the lock stays. Confirm no other run is active, then `terraform force-unlock <LOCK_ID>`.
- **State inspection is read-only where possible:** `terraform state list`, `terraform state show <address>`, `terraform output`. Never hand-edit state; use `moved`, `import` or `terraform state mv`.
- **Recovery:** keep object versioning on the state bucket. [H1.10 state recovery](../../use-cases/heavy/H1.10-state-recovery-move-import.md) covers pulling, restoring and re-pushing state.
- **Separate blast radius:** one state per environment and per layer (network, data, app), wired together with remote state outputs or explicit inputs.
