# gcp/firewall-rules

Map-driven Google Compute Engine firewall rules for an existing VPC, plus an optional IAP-only SSH rule, so ingress and egress policy lives in one reviewable place.

## What it creates

| Resource | Purpose |
|---|---|
| `google_compute_firewall` (this) | One rule per `rules` entry, named `<name_prefix>-<environment>-<key>`; allow or deny blocks are rendered from the rule's protocol/port lists. |
| `google_compute_firewall` (allow_iap_ssh) | Created when `allow_iap_ssh = true`; admits TCP 22 only from `35.235.240.0/20` (Identity-Aware Proxy). |

Minimum provider version: `hashicorp/google ~> 6.0`. The module uses the caller's provider credentials and project; it never creates the network itself - pair it with the `vpc-network` module or an existing VPC.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | GCP project ID that owns the rules. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Lowercase prefix for rule names. |
| `network` | `string` | n/a | VPC network name or self link. |
| `rules` | `map(object)` | `{}` | Rules keyed by short name: `direction`, `priority`, `description`, `source_ranges`, `destination_ranges`, `source_tags`, `target_tags`, `allow`/`deny` lists of `{ protocol, ports }`, `disabled`. |
| `allow_iap_ssh` | `bool` | `true` | Create the IAP-only SSH rule. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

Rule constraints enforced by `validation`: key matches a lowercase slug; direction is `INGRESS` or `EGRESS`; priority is 0-65535; exactly one of `allow` or `deny` is non-empty; INGRESS needs `source_ranges` or `source_tags`, EGRESS needs `destination_ranges`; CIDRs must parse; ports are numbers or `start-end` ranges.

## Outputs

| Name | Description |
|---|---|
| `rule_names` | Map of rule key to firewall rule name. |
| `rule_self_links` | Map of rule key to firewall rule self link. |
| `iap_ssh_rule_name` | Name of the IAP SSH rule, or null. |
| `firewall_names` | Flat list of every rule name created, including the IAP rule. |

## Usage

```hcl
module "firewalls" {
  source = "./modules/firewall-rules"

  project     = "example-project"
  environment = "dev"
  name_prefix = "acme-demo"
  network     = module.vpc.network_name

  rules = {
    web = {
      description   = "HTTP and HTTPS from load balancer ranges"
      source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
      target_tags   = ["web"]
      allow = [
        { protocol = "tcp", ports = ["80", "443"] },
      ]
    }
    deny-egress-admin = {
      direction          = "EGRESS"
      priority           = 2000
      destination_ranges = ["0.0.0.0/0"]
      deny = [
        { protocol = "tcp", ports = ["22", "3389"] },
      ]
    }
  }
}
```

## Cost and cleanup

Firewall rules are free; VMs and load balancers behind them bill normally. `terraform destroy` removes all rules this module created, including the IAP SSH rule - leaves with no other rules lose SSH access through IAP. GCP evaluates rules by priority, so a low-priority allow can be shadowed by a higher-priority deny; keep the numeric priorities visible in the map.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
