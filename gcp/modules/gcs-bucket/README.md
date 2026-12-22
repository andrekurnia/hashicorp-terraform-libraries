# gcp/gcs-bucket

Private Cloud Storage bucket `<name_prefix>-<environment>-<bucket_suffix>` with uniform bucket-level access, enforced public access prevention, versioning and optional CMEK.

## What it creates

| Resource | Purpose |
|---|---|
| `google_storage_bucket` | Bucket with uniform bucket-level access, `public_access_prevention = "enforced"`, optional versioning, optional CMEK encryption and an optional lifecycle rule that deletes archived (noncurrent) versions. |

Minimum provider version: `hashicorp/google ~> 6.0`. Access is IAM-only: grant `roles/storage.objectViewer`, `roles/storage.objectAdmin` and so on to users or service accounts; no bucket ACLs or public objects are possible with public access prevention enforced.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID that owns the bucket. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Globally unique lowercase prefix for the bucket name. |
| `bucket_suffix` | `string` | `"data"` | Suffix for the derived bucket name. |
| `location` | `string` | `"US"` | Multi-region or region. |
| `storage_class` | `string` | `"STANDARD"` | Default storage class. |
| `versioning_enabled` | `bool` | `true` | Keep every object version. |
| `kms_key_name` | `string` | `null` | Optional Cloud KMS key for CMEK. |
| `delete_archived_versions` | `bool` | `false` | Delete noncurrent versions automatically. |
| `labels` | `map(string)` | `{}` | Extra labels; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `bucket_name` | Globally unique bucket name. |
| `bucket_url` | `gs://` URL of the bucket. |
| `bucket_self_link` | Self link of the bucket. |

## Usage

```hcl
module "bucket" {
  source = "./modules/gcs-bucket"

  project     = "acme-payments-prod"
  environment = "prod"
  name_prefix = "acme-payments-logs"
  location    = "EU"

  labels = {
    cost_center = "ops"
  }
}
```

Bucket names are globally unique and must be lowercase letters, digits, hyphens and underscores; the derived name uses only lowercase letters, digits and hyphens. Keep an organisation hint in `name_prefix`.

## Cost and cleanup

Billed per GiB-month by storage class, plus operations and network egress. Multi-region (US, EU) costs more than a single region. Versioning keeps noncurrent versions until they are deleted (or `delete_archived_versions = true`). A bucket cannot be deleted while it holds objects or versions; empty it with `gcloud storage rm --recursive gs://<bucket>/**` before `terraform destroy`.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
