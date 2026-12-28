# aws/security-group - basic example

Creates security group `acme-demo-dev-app` in the account's default VPC with one inbound rule (HTTPS from `10.0.0.0/8`) and one outbound rule (HTTPS to `0.0.0.0/0`). Nothing else is open. Authenticate with short-lived credentials first (for example `aws sso login` or an assumed role); never put keys in files.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

`plan` shows 4 resources to add: the security group, one ingress rule, one egress rule and a data source read of the default VPC.

## Verify

```bash
aws ec2 describe-security-groups --group-ids "$(terraform output -raw security_group_id)" \
  --query 'SecurityGroups[0].{Name:GroupName,Ingress:IpPermissions,Egress:IpPermissionsEgress}' \
  --output json
```

Expected outputs:

- `security_group_id` - ID of the new security group (`sg-...`)
- `security_group_arn` - ARN of the security group
- `security_group_name` - `acme-demo-dev-app`

The description shows only port 443 from `10.0.0.0/8` inbound and port 443 outbound; there is no port 22 or port 80 rule.

## Destroy / cost

```bash
terraform destroy
```

Security groups and rules are free. Destroy succeeds only while no other resource references the group.
