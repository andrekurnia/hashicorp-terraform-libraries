# aws/alb - basic example

Creates an internal Application Load Balancer `acme-demo-dev-lb` in the account's default VPC, a target group on port 8080, a security group that accepts HTTP from `10.0.0.0/8` and an HTTP listener on port 80. No HTTPS listener is created because no ACM certificate is passed. Authenticate with short-lived credentials first (for example `aws sso login` or an assumed role).

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

`plan` shows the security group and its rules, the load balancer, the target group and the HTTP listener. Provisioning an ALB takes a couple of minutes.

## Verify

```bash
aws elbv2 describe-load-balancers --load-balancer-arns "$(terraform output -raw alb_arn)" \
  --query 'LoadBalancers[0].{Scheme:Scheme,State:State.Code,DNS:DNSName}' --output json
aws elbv2 describe-listeners --load-balancer-arn "$(terraform output -raw alb_arn)" \
  --query 'Listeners[].{Port:Port,Protocol:Protocol}' --output json
```

Expected outputs:

- `alb_arn` - ARN of the load balancer
- `alb_arn_suffix` - `app/acme-demo-dev-lb/<id>` used in CloudWatch dimensions
- `alb_dns_name` - `internal-acme-demo-dev-lb-<id>.elb.amazonaws.com`
- `alb_zone_id` - Route 53 alias zone ID for the region
- `target_group_arn` - ARN of the `acme-demo-dev-lb-tg` target group
- `target_group_name` - `acme-demo-dev-lb-tg`
- `http_listener_arn` - ARN of the port 80 listener
- `https_listener_arn` - `null` in this example

The load balancer shows `Scheme: internal` and one listener on port 80; the target group is empty until you register targets with `aws_lb_target_group_attachment`.

## Destroy / cost

The load balancer bills hourly plus LCU usage even while no targets are registered. Deletion protection is on by default; disable it and apply before destroying:

```bash
terraform apply -var="enable_deletion_protection=false"
terraform destroy
```
