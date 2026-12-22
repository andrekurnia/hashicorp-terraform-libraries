# aws/ec2-baseline - basic example

Launches one hardened Amazon Linux 2023 instance into the account's default VPC, with IMDSv2 required, an encrypted root volume, no inbound rules and an SSM role for Session Manager access. The AMI is resolved from the public SSM parameter at plan time.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Verify

```bash
aws ec2 describe-instances --instance-ids "$(terraform output -raw instance_id)" \
  --query 'Reservations[].Instances[].{State:State.Name,Metadata:MetadataOptions,Encrypted:BlockDeviceMappings[].Ebs.Encrypted}' \
  --output json
aws ssm start-session --target "$(terraform output -raw instance_id)"
```

Expected outputs:

- `instance_id` - ID of the new instance
- `private_ip` - private address inside the default VPC
- `security_group_id` - ID of the generated security group
- `iam_role_arn` - ARN of the SSM role

## Destroy / cost

```bash
terraform destroy
```

The instance bills hourly while running. Destroying terminates it and deletes the root volume and security group.
