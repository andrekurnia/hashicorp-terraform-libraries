# kubernetes/network-policy

Default-deny ingress, optional default-deny egress with a DNS allowance, and keyed ingress allow policies for one namespace - the network boundary that RBAC alone does not provide.

## What it creates

| Resource | Purpose |
|---|---|
| `kubernetes_network_policy_v1` (deny_ingress) | `<name_prefix>-<environment>-deny-ingress`: selects every pod in the namespace and denies all ingress unless another policy allows it. |
| `kubernetes_network_policy_v1` (deny_egress) | Created when `default_deny_egress = true`; denies all egress from every pod in the namespace. |
| `kubernetes_network_policy_v1` (allow_dns_egress) | Created when egress is denied and `allow_dns_egress = true`; allows UDP/TCP 53 to pods in `dns_namespace`. |
| `kubernetes_network_policy_v1` (allow_ingress) | One policy `<name_prefix>-<environment>-allow-<key>` per `allow_ingress_rules` entry, admitting the listed ports from listed namespaces and/or a CIDR. |

Minimum provider version: `hashicorp/kubernetes ~> 2.0`. NetworkPolicy is enforced by the cluster's CNI plugin (Calico, Cilium, Azure CNI, GKE Dataplane V2 and others); kind/flannel ignores policies unless you enable enforcement.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every label set. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive policy names. |
| `namespace` | `string` | n/a | Namespace the policies are created in. |
| `default_deny_ingress` | `bool` | `true` | Create the default-deny ingress policy. |
| `default_deny_egress` | `bool` | `false` | Create the default-deny egress policy. |
| `allow_dns_egress` | `bool` | `true` | Allow UDP/TCP 53 to `dns_namespace` when egress is denied. |
| `dns_namespace` | `string` | `"kube-system"` | Namespace that runs cluster DNS. |
| `allow_ingress_rules` | `map(object)` | `{}` | Keyed ingress allow rules: `ports` (`protocol`, optional `port`), `from_namespaces` and/or `cidr`. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `deny_ingress_policy_name` | Name of the default-deny ingress policy, or null. |
| `deny_egress_policy_name` | Name of the default-deny egress policy, or null. |
| `dns_egress_policy_name` | Name of the DNS egress allow policy, or null. |
| `allow_ingress_policy_names` | Map of rule key to policy name. |
| `policy_names` | All policy names created by this module. |

## Usage

```hcl
module "network_policy" {
  source = "./modules/network-policy"

  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  namespace   = module.namespace.namespace_name

  default_deny_ingress = true
  default_deny_egress  = true
  allow_dns_egress     = true

  allow_ingress_rules = {
    web = {
      ports = [{ protocol = "TCP", port = "8080" }]
      from_namespaces = ["ingress-nginx"]
    }
    metrics = {
      ports           = [{ protocol = "TCP", port = "9090" }]
      from_namespaces = ["monitoring"]
    }
  }
}
```

## Cost and cleanup

NetworkPolicies are free Kubernetes objects. `terraform destroy` removes the policies; traffic that was denied before becomes open again as soon as the default-deny policy is gone, so keep the policies in the same root as the namespace. A policy with an empty `ports` list admits every port from the listed sources - always list ports unless that is deliberate.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
