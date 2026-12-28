# aws/alb

Internal-by-default Application Load Balancer with a target group, an HTTP listener and an optional HTTPS listener that terminates TLS and redirects HTTP to HTTPS.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_lb` | Application load balancer `<name_prefix>-<environment>-<alb_suffix>`, internal unless `internal = false`, drops invalid header fields, deletion protection on by default. |
| `aws_lb_target_group` | Instance target group `<name>-tg` with health checks derived from `health_check_*` inputs. |
| `aws_lb_listener` (http) | Listener on `listener_port`; forwards to the target group, or returns a 301 redirect to HTTPS when `certificate_arn` is set. |
| `aws_lb_listener` (https) | Created only when `certificate_arn` is set; port 443, `ssl_policy` (TLS 1.2+ by default) and forwarding default action. |

Minimum provider version: `hashicorp/aws ~> 6.0`. Instance registration is intentionally left to the caller (`aws_lb_target_group_attachment` with `module.alb.target_group_arn`) so the module does not need to know about instances.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Lowercase prefix for the load balancer name. |
| `alb_suffix` | `string` | `"lb"` | Suffix distinguishing several load balancers. |
| `internal` | `bool` | `true` | Keep the load balancer internal; `false` makes it internet-facing. |
| `vpc_id` | `string` | n/a | VPC that owns the target group. |
| `subnet_ids` | `list(string)` | n/a | At least two distinct subnets in different availability zones. |
| `security_group_ids` | `list(string)` | n/a | Security groups attached to the load balancer. |
| `listener_port` | `number` | `80` | HTTP listener port (must not be 443). |
| `target_port` | `number` | `8080` | Port the backend instances listen on. |
| `target_protocol` | `string` | `"HTTP"` | `HTTP` or `HTTPS` for targets and health checks. |
| `health_check_path` | `string` | `"/"` | Health check path. |
| `health_check_matcher` | `string` | `"200-399"` | Status code(s) treated as healthy. |
| `deregistration_delay` | `number` | `30` | Seconds before a draining target is removed. |
| `idle_timeout` | `number` | `60` | Idle connection timeout in seconds. |
| `enable_deletion_protection` | `bool` | `true` | Block accidental deletion of the load balancer. |
| `enable_http2` | `bool` | `true` | Enable HTTP/2 on HTTPS listeners. |
| `enable_cross_zone_load_balancing` | `bool` | `true` | Balance across all enabled zones. |
| `certificate_arn` | `string` | `null` | ACM certificate ARN; enables the HTTPS listener and HTTP-to-HTTPS redirect. |
| `ssl_policy` | `string` | `"ELBSecurityPolicy-TLS13-1-2-2021-06"` | TLS policy for the HTTPS listener. |
| `tags` | `map(string)` | `{}` | Extra tags merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `alb_arn` | ARN of the load balancer. |
| `alb_arn_suffix` | ARN suffix for CloudWatch metrics. |
| `alb_dns_name` | DNS name of the load balancer. |
| `alb_zone_id` | Hosted zone ID for Route 53 alias records. |
| `target_group_arn` | ARN of the target group for attachments. |
| `target_group_name` | Name of the target group. |
| `http_listener_arn` | ARN of the HTTP listener. |
| `https_listener_arn` | ARN of the HTTPS listener, or null when no certificate is set. |

## Usage

```hcl
module "alb_sg" {
  source = "./modules/security-group"

  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  sg_suffix   = "alb"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = {
    http = {
      description = "HTTP from the internet"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
}

module "alb" {
  source = "./modules/alb"

  project            = "demo"
  environment        = "dev"
  name_prefix        = "acme-demo"
  internal           = false
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.security_group_id]
  target_port        = 8080
}

resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = module.alb.target_group_arn
  target_id        = module.web.instance_id
  port             = 8080
}
```

## Cost and cleanup

An Application Load Balancer bills hourly plus LCU usage; there is no charge for idle target groups besides the hourly load balancer fee. `enable_deletion_protection = true` by default: apply with `enable_deletion_protection = false` before `terraform destroy`. Targets that fail health checks respond with 503 through the load balancer even though AWS keeps the instances running.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
