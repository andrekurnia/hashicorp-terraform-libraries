# aws/security-group

Security group named `<name_prefix>-<environment>-<sg_suffix>` with no inbound access by default and keyed ingress/egress rule resources that validate protocol, port and target combinations before planning.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_security_group` | Security group in `vpc_id`, tagged with `project`, `environment` and `managed_by`. |
| `aws_vpc_security_group_ingress_rule` | One rule per `ingress_rules` entry; each targets a single CIDR or a referenced security group. |
| `aws_vpc_security_group_egress_rule` | One rule per `egress_rules` entry; defaults to allow-all IPv4 egress because AWS denies all egress when none exists. |

Minimum provider version: `hashicorp/aws ~> 6.0` (the separate `aws_vpc_security_group_*_rule` resources are the supported way to manage rules; inline `ingress`/`egress` blocks conflict with them).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Lowercase prefix for `<name_prefix>-<environment>-<sg_suffix>`. |
| `sg_suffix` | `string` | `"app"` | Suffix distinguishing groups that share a prefix (`web`, `app`, `db`). |
| `description` | `string` | `"Managed by Terraform"` | Description of the security group (3-255 characters). |
| `vpc_id` | `string` | n/a | VPC that owns the security group. |
| `ingress_rules` | `map(object)` | `{}` | Inbound rules keyed by short name: `ip_protocol`, optional `from_port`/`to_port`/`description`, and exactly one of `cidr_ipv4`, `cidr_ipv6`, `referenced_security_group_id`. |
| `egress_rules` | `map(object)` | allow-all IPv4 | Outbound rules with the same shape as `ingress_rules`. |
| `tags` | `map(string)` | `{}` | Extra tags merged last; override standard keys. |

Rule constraints enforced by `validation`: protocol is `tcp`, `udp`, `icmp`, `icmpv6` or `-1`; ports are required and within 1-65535 unless the protocol is `-1`; exactly one target is set per rule; CIDRs must parse.

## Outputs

| Name | Description |
|---|---|
| `security_group_id` | ID of the security group. |
| `security_group_arn` | ARN of the security group. |
| `security_group_name` | Name of the security group. |

## Usage

```hcl
module "web_sg" {
  source = "./modules/security-group"

  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  sg_suffix   = "web"
  description = "Public web tier"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = {
    https = {
      description = "HTTPS from the internet"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  egress_rules = {
    app-to-api = {
      description                  = "API port to the app tier security group"
      ip_protocol                  = "tcp"
      from_port                    = 8080
      to_port                      = 8080
      referenced_security_group_id = module.app_sg.security_group_id
    }
  }
}
```

## Cost and cleanup

Security groups and their rules are free; you pay only for the resources that attach to them. `terraform destroy` removes the rules before the group. A group that is still referenced by another group, ENI or load balancer fails to delete until the referencing resource is removed.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
