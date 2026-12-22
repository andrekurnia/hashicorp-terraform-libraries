# aws/web-app-stack - three-tier example

Composes the `vpc`, `ec2-baseline` and `rds-postgres` modules into a small private three-tier stack: a two-AZ VPC with one NAT gateway, a hardened web instance in a private subnet reachable only through SSM Session Manager, and a private PostgreSQL database whose security group accepts port 5432 from the web instance's security group only.

## What it creates

| Layer | Resources |
|---|---|
| Network | VPC `10.20.0.0/16`, two public and two private subnets, internet gateway, one NAT gateway, route tables, flow logs. |
| Web tier | `acme-demo-dev-web` EC2 instance in private subnet 1, encrypted gp3 root volume, IMDSv2 required, SSM role, security group allowing the app port from the VPC CIDR. |
| Data tier | `acme-demo-dev-app` RDS PostgreSQL instance in both private subnets, not publicly accessible, encrypted, RDS-managed master password in Secrets Manager, security group allowing 5432 from the web security group. |

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set ami_id to a real Amazon Linux 2023 AMI in your region
terraform init
terraform plan
terraform apply
```

Provisioning the NAT gateway, EC2 instance and RDS instance takes several minutes. RDS reports `Still creating...` for a while before the apply completes.

## Verify

```bash
terraform output
aws ec2 describe-instances --instance-ids "$(terraform output -raw web_instance_id)" \
  --query 'Reservations[].Instances[].{State:State.Name,PrivateIp:PrivateIpAddress,PublicIp:PublicIpAddress,Metadata:MetadataOptions.HttpTokens}' \
  --output json
aws rds describe-db-instances --db-instance-identifier "$(terraform output -raw db_instance_id)" \
  --query 'DBInstances[].{Public:PubliclyAccessible,Encrypted:StorageEncrypted,DeletionProtection:DeletionProtection}' \
  --output json
aws secretsmanager get-secret-value --secret-id "$(terraform output -raw db_master_user_secret_arn)" --query SecretString --output text
```

Expected outputs:

- `vpc_id` - ID of the new VPC
- `web_instance_id` - ID of the web instance; connect with `aws ssm start-session --target "$(terraform output -raw web_instance_id)"`
- `web_private_ip` - private address inside `10.20.x.x`
- `db_instance_id` - `acme-demo-dev-app`
- `db_endpoint` - `acme-demo-dev-app.<random>.<region>.rds.amazonaws.com:5432`
- `db_master_user_secret_arn` - ARN of the generated Secrets Manager secret

From inside the web instance (after installing `psql`), connecting to `db_endpoint` as the master user with the password from Secrets Manager succeeds; connecting from anywhere outside the web security group times out.

## Destroy / cost

Cost drivers: NAT gateway (hourly plus data), EC2 instance and gp3 volume, RDS instance and storage, CloudWatch Logs for flow logs, and a small Secrets Manager charge. Deletion protection blocks `terraform destroy`; disable it first:

```bash
terraform apply -var="db_deletion_protection=false"
terraform destroy
```

A final snapshot named `acme-demo-dev-app-final` is kept by default (`skip_final_snapshot = false` in the module); delete it in the RDS console when you no longer need it. See [M1.1](../../../use-cases/mid/M1.1-aws-three-tier-web-app.md) for the guided walkthrough.
