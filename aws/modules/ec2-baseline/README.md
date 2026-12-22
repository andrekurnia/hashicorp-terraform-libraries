# aws/ec2-baseline

Hardened EC2 instance baseline: IMDSv2 required, encrypted root volume, no inbound rules by default, and a least-privilege SSM role for keyless shell access.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_instance` | Instance named `<name_prefix>-<environment>-<instance_suffix>` with IMDSv2 enforced and detailed monitoring on. |
| `aws_security_group` + ingress/egress rules | No inbound rules unless `ingress_rules` is set; outbound allowed. |
| `module ssm_role` (`../iam-role`) | Only when `enable_ssm = true`: role with AWS managed `AmazonSSMManagedInstanceCore`, plus instance profile. |

Minimum provider version: `hashicorp/aws ~> 6.0` (uses `aws_vpc_security_group_ingress_rule` / `aws_vpc_security_group_egress_rule`).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for derived names. |
| `instance_suffix` | `string` | `"app"` | Suffix for the derived instance name. |
| `ami_id` | `string` | n/a | Region-specific AMI ID. |
| `instance_type` | `string` | `"t3.micro"` | EC2 instance type. |
| `subnet_id` | `string` | n/a | Subnet to launch in. |
| `vpc_id` | `string` | n/a | VPC for the security group. |
| `ingress_rules` | `map(object)` | `{}` | Inbound rules keyed by name. |
| `enable_ssm` | `bool` | `true` | Create the SSM role and instance profile. |
| `iam_instance_profile_name` | `string` | `null` | Existing profile used when `enable_ssm` is false. |
| `key_name` | `string` | `null` | Optional SSH key pair. |
| `associate_public_ip_address` | `bool` | `false` | Assign a public IPv4 address. |
| `root_volume_size_gb` | `number` | `20` | Root volume size in GiB. |
| `root_volume_type` | `string` | `"gp3"` | Root volume type. |
| `kms_key_arn` | `string` | `null` | Optional KMS key for the root volume. |
| `detailed_monitoring` | `bool` | `true` | One-minute CloudWatch metrics. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `instance_id` | ID of the EC2 instance. |
| `private_ip` | Private IPv4 address of the instance. |
| `security_group_id` | ID of the instance security group. |
| `iam_role_arn` | ARN of the generated SSM role, or `null`. |

## Usage

```hcl
module "web" {
  source = "./modules/ec2-baseline"

  project         = "payments"
  environment     = "prod"
  name_prefix     = "acme-payments"
  instance_suffix = "web"
  ami_id          = "ami-0123456789abcdef0"
  subnet_id       = module.vpc.private_subnet_ids[0]
  vpc_id          = module.vpc.vpc_id
}
```

Connect with Session Manager after apply:

```bash
aws ssm start-session --target "$(terraform output -raw web_instance_id)"
```

## Cost and cleanup

The instance bills per second while running; gp3 storage, detailed monitoring metrics and any public IPv4 are extra. SSM Session Manager has no additional charge. `terraform destroy` terminates the instance and releases the root volume and security group; the SSM role is removed by the nested module.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
