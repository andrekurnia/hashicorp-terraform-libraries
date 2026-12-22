# gcp/gcs-bucket - basic example

Creates a private, versioned bucket `acme-demo-dev-data` in the `US` multi-region with uniform bucket-level access, public access prevention enforced and default Google-managed encryption. Nothing is readable without an IAM grant.

## Run it

```bash
gcloud auth application-default login
cp terraform.tfvars.example terraform.tfvars
# set project to your own project ID and change name_prefix to a unique value
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gcloud storage buckets describe "gs://$(terraform output -raw bucket_name)" \
  --format='yaml(name,location,storageClass,uniformBucketLevelAccess,publicAccessPrevention,versioning)'
gcloud storage buckets get-iam-policy "gs://$(terraform output -raw bucket_name)"
```

Expected outputs:

- `bucket_name` - `acme-demo-dev-data` (or your chosen prefix)
- `bucket_url` - `gs://acme-demo-dev-data`
- `bucket_self_link` - `https://storage.googleapis.com/storage/v1/b/acme-demo-dev-data`

The IAM policy only lists the project's default inherited bindings; no `allUsers` or `allAuthenticatedUsers` member can be added while public access prevention is enforced.

## Destroy / cost

Storage is billed per GiB-month plus operations and egress; a multi-region bucket costs more than a single region. `terraform destroy` fails while objects or versions remain: empty the bucket first with `gcloud storage rm --recursive "gs://$(terraform output -raw bucket_name)/**"`, then destroy.
