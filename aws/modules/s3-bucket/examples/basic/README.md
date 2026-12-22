# aws/s3-bucket - basic example

Creates one private, encrypted, versioned bucket. Authenticate with short-lived credentials first (for example `aws sso login` or an assumed role); never put keys in files.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

`plan` shows 8 resources to add (bucket, ownership, public access block, versioning, encryption, lifecycle, policy, IAM policy document read).

## Verify

```bash
aws s3api get-public-access-block --bucket "$(terraform output -raw bucket_id)"
aws s3api get-bucket-versioning --bucket "$(terraform output -raw bucket_id)"
```

Expected outputs:

- `bucket_id` - `acme-demo-dev-data`
- `bucket_arn` - ARN of the bucket
- `bucket_regional_domain_name` - regional endpoint such as `acme-demo-dev-data.s3.us-east-1.amazonaws.com`

The console shows Block all public access = On, Default encryption = SSE-S3.

## Destroy / cost

```bash
terraform destroy
```

Usage-based cost only; an empty bucket costs nothing. `force_destroy` is `false`, so the destroy fails once objects exist - empty the bucket first.
