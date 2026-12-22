# kubernetes/namespace

Namespace `<name_prefix>-<environment>-<namespace_suffix>` with standard labels and optional ResourceQuota and LimitRange guardrails.

## What it creates

| Resource | Purpose |
|---|---|
| `kubernetes_namespace_v1` | Namespace carrying `project`, `environment`, `managed_by` labels plus `labels` and `annotations`. |
| `kubernetes_resource_quota_v1` | Created only when `resource_quota_hard` is non-empty; named `<namespace>-quota`. |
| `kubernetes_limit_range_v1` | Created only when `limit_range_defaults` is non-empty; named `<namespace>-limits`, sets container defaults and default requests. |

Minimum provider version: `hashicorp/kubernetes ~> 2.0`. The module uses whatever cluster the caller's provider block points at; it never configures a cluster itself.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every label set. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the namespace name. |
| `namespace_suffix` | `string` | `"app"` | DNS label appended to the namespace name. |
| `annotations` | `map(string)` | `{}` | Optional metadata annotations placed on the namespace. |
| `resource_quota_hard` | `map(string)` | `{}` | Hard limits for a ResourceQuota. Empty disables it. |
| `limit_range_defaults` | `map(string)` | `{}` | Default container limits and requests for a LimitRange. Empty disables it. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `namespace_name` | Name of the created namespace. |
| `resource_quota_name` | Name of the ResourceQuota, or null when none was requested. |
| `limit_range_name` | Name of the LimitRange, or null when none was requested. |

## Usage

```hcl
module "namespace" {
  source = "./modules/namespace"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-payments"

  resource_quota_hard  = { pods = "40", "requests.cpu" = "8", "requests.memory" = "16Gi" }
  limit_range_defaults = { cpu = "500m", memory = "512Mi" }
}
```

## Cost and cleanup

Namespaces are free; the quota and LimitRange only constrain workloads. Deleting a namespace deletes every object inside it; `terraform destroy` removes the namespace before the quota and LimitRange it contains, so expect a brief recreation order if you remove the namespace alone.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
