# aws/state-backend - basic example

Creates the S3 state bucket and DynamoDB lock table for one environment. Apply this root with local state once; every other root in the project then uses the S3 backend that points at the outputs.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# edit name_prefix to a globally unique value you own
terraform init
terraform plan
terraform apply
```

## Verify

```bash
terraform output
aws s3api get-bucket-versioning --bucket "$(terraform output -raw state_bucket_id)"
aws dynamodb describe-table --table-name "$(terraform output -raw lock_table_name)" \
  --query 'Table.{Billing:BillingModeSummary.BillingMode,DeletionProtection:DeletionProtectionEnabled,PITR:PointInTimeRecoveryDescription.PointInTimeRecoveryStatus}'
```

Expected outputs:

- `state_bucket_id` - `acme-demo-dev-tfstate` (or your chosen prefix)
- `state_bucket_arn` - ARN of the bucket
- `lock_table_name` - `acme-demo-dev-tfstate-lock`
- `lock_table_arn` - ARN of the table

## Destroy / cost

Storage and DynamoDB on-demand requests cost cents per month. Do not destroy the state bucket while other roots still use it. To tear down the demo: delete every object and version in the bucket, disable deletion protection on the table with `aws dynamodb update-table --table-name <name> --no-deletion-protection-enabled`, then `terraform destroy`.
