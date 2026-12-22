# aws/vpc

VPC with public and private subnets across one to four availability zones, NAT egress for private subnets, and VPC flow logs on by default.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_vpc` | VPC with DNS support and hostnames enabled. |
| `aws_internet_gateway` | Internet gateway for the public route table only. |
| `aws_subnet` (public, private) | One public and one private `/24` per availability zone, derived from `vpc_cidr`. Public subnets never auto-assign public IPs. |
| `aws_eip` + `aws_nat_gateway` | One NAT gateway by default, or one per AZ with `single_nat_gateway = false`. |
| `aws_route_table`, `aws_route`, `aws_route_table_association` | Public subnets route to the IGW; each private subnet routes to a NAT gateway. |
| `aws_flow_log`, `aws_cloudwatch_log_group`, `aws_iam_role`, `aws_iam_role_policy` | Flow logs for all traffic with a dedicated least-privilege role. |

Minimum provider version: `hashicorp/aws ~> 6.0`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for VPC, subnet, route table and log names. |
| `vpc_cidr` | `string` | `"10.0.0.0/16"` | VPC CIDR block between `/16` and `/24`. |
| `availability_zones` | `list(string)` | n/a | 1-4 distinct zones to spread subnets across. |
| `single_nat_gateway` | `bool` | `true` | One shared NAT gateway (cheaper) instead of one per AZ. |
| `enable_dns_hostnames` | `bool` | `true` | Enable DNS hostnames in the VPC. |
| `enable_flow_logs` | `bool` | `true` | Send flow logs to CloudWatch Logs. |
| `flow_logs_retention_days` | `number` | `30` | Log retention (7, 14, 30, 90, 180 or 365). |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | ID of the VPC. |
| `vpc_cidr_block` | IPv4 CIDR block of the VPC. |
| `public_subnet_ids` | Public subnet IDs in availability zone order. |
| `private_subnet_ids` | Private subnet IDs in availability zone order. |
| `availability_zones` | Zones used by the subnets. |

## Usage

```hcl
module "vpc" {
  source = "./modules/vpc"

  project            = "payments"
  environment        = "prod"
  name_prefix        = "acme-payments"
  vpc_cidr           = "10.20.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]

  # Production: one NAT gateway per AZ
  single_nat_gateway = false
}
```

## Cost and cleanup

A NAT gateway costs an hourly charge per gateway plus per-GB processed; keeping `single_nat_gateway = true` in dev cuts this roughly in half for two AZs. Elastic IPs attached to a NAT gateway are free while attached. Flow logs cost CloudWatch Logs ingestion and storage. `terraform destroy` removes everything; the NAT gateways in public subnets are destroyed before the IGW they depend on.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
