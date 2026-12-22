# aws/iam-role - basic example

Creates a role trusted by EC2 with one resource-scoped inline policy and an instance profile.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Verify

```bash
aws iam get-role --role-name "$(terraform output -raw role_name)"
aws iam list-role-policies --role-name "$(terraform output -raw role_name)"
aws iam list-attached-role-policies --role-name "$(terraform output -raw role_name)"
```

Expected outputs:

- `role_name` - `acme-demo-dev-reader`
- `role_arn` - ARN of the role
- `role_id` - unique role ID
- `instance_profile_name` - `acme-demo-dev-reader`

## Destroy / cost

```bash
terraform destroy
```

IAM resources are free. The instance profile must not be attached to a running instance when destroying.
