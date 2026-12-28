# aws/web-app-stack - three-tier example

Composes the `vpc`, `security-group`, `alb`, `ec2-baseline` and `rds-postgres` modules into a small three-tier stack: a two-AZ VPC with one NAT gateway, an Application Load Balancer in the public subnets, a hardened web instance in a private subnet that accepts the app port only from the load balancer security group and is reachable for administration only through SSM Session Manager, and a private PostgreSQL database whose security group accepts port 5432 from the web instance's security group only.

## What it creates

| Layer | Resources |
|---|---|
| Network | VPC `10.20.0.0/16`, two public and two private subnets, internet gateway, one NAT gateway, route tables, flow logs. |
| Edge | `acme-demo-dev-alb` security group (80/443 from `alb_ingress_cidr`), `acme-demo-dev-lb` Application Load Balancer in the public subnets with target group `acme-demo-dev-lb-tg` and the web instance registered on `app_port`. Internal and HTTP-only by default; internet-facing HTTPS on 443 with an HTTP 301 redirect when `certificate_arn` is set. |
| Web tier | `acme-demo-dev-web` EC2 instance in private subnet 1, encrypted gp3 root volume, IMDSv2 required, SSM role, security group with no CIDR ingress: one rule admits `app_port` from the load balancer security group only. |
| Data tier | `acme-demo-dev-app` RDS PostgreSQL instance in both private subnets, not publicly accessible, encrypted, RDS-managed master password in Secrets Manager, security group allowing 5432 from the web security group. |

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set ami_id to a real Amazon Linux 2023 AMI in your region
terraform init
terraform plan
terraform apply
```

Provisioning the NAT gateway, load balancer, EC2 instance and RDS instance takes several minutes. RDS reports `Still creating...` for a while before the apply completes. The web instance has no application installed by this example; the target group stays unhealthy until a process answers `health_check_path` on `app_port`.

## Verify

```bash
terraform output
aws elbv2 describe-load-balancers --load-balancer-arns "$(terraform output -raw alb_arn)" \
  --query 'LoadBalancers[0].{Scheme:Scheme,State:State.Code,DNS:DNSName}' --output json
aws elbv2 describe-listeners --load-balancer-arn "$(terraform output -raw alb_arn)" \
  --query 'Listeners[].{Port:Port,Protocol:Protocol,Default:DefaultActions[0].Type}' --output table
aws elbv2 describe-target-health --target-group-arn "$(terraform output -raw alb_target_group_arn)" \
  --query 'TargetHealthDescriptions[].{Target:Target.Id,Port:Port,State:TargetHealth.State}' --output table
aws ec2 describe-instances --instance-ids "$(terraform output -raw web_instance_id)" \
  --query 'Reservations[].Instances[].{State:State.Name,PrivateIp:PrivateIpAddress,PublicIp:PublicIpAddress,Metadata:MetadataOptions.HttpTokens}' \
  --output json
aws rds describe-db-instances --db-instance-identifier "$(terraform output -raw db_instance_id)" \
  --query 'DBInstances[].{Public:PubliclyAccessible,Encrypted:StorageEncrypted,DeletionProtection:DeletionProtection}' \
  --output json
```

Expected outputs:

- `vpc_id` - ID of the new VPC
- `alb_arn` - ARN of the `acme-demo-dev-lb` load balancer
- `alb_dns_name` - `acme-demo-dev-lb-<hash>.<region>.elb.amazonaws.com` style DNS name
- `alb_target_group_arn` - ARN of `acme-demo-dev-lb-tg`
- `web_instance_id` - ID of the web instance; connect with `aws ssm start-session --target "$(terraform output -raw web_instance_id)"`
- `web_private_ip` - private address inside `10.20.x.x`
- `db_instance_id` - `<name_prefix>-<environment>-app`, for example `acme-demo-dev-app`
- `db_endpoint` - `<db_instance_id>.<random>.<region>.rds.amazonaws.com:5432`
- `db_master_user_secret_arn` - ARN of the generated Secrets Manager secret

The load balancer shows `Scheme: internal` and one HTTP listener while `certificate_arn` is null; pass an ACM certificate ARN to get `Scheme: internet-facing`, an HTTPS listener on 443 and a 301 redirect on port 80. The target shows `State: unhealthy` until the instance serves a 200-399 response on `health_check_path`. From inside the web instance (after installing `psql`), connecting to `db_endpoint` as the master user with the password from Secrets Manager succeeds; connecting from anywhere outside the web security group times out.

## Destroy / cost

Cost drivers: NAT gateway (hourly plus data), Application Load Balancer (hourly plus LCU, roughly 0.02-0.03 USD/h in most regions), EC2 instance and gp3 volume, RDS instance and storage, CloudWatch Logs for flow logs, and a small Secrets Manager charge. Both deletion protections block `terraform destroy`; disable them first:

```bash
terraform apply -var="db_deletion_protection=false" -var="alb_deletion_protection=false"
terraform destroy
```

A final snapshot named after the database instance is kept by default (`skip_final_snapshot = false` in the module); delete it in the RDS console when you no longer need it. See [M1.1](../../../use-cases/mid/M1.1-aws-three-tier-web-app.md) for the guided walkthrough and [C1.20](../../../use-cases/common/C1.20-aws-application-load-balancer.md) for the load balancer module alone.
