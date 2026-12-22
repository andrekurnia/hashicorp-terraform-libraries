# helm/release

Generic Helm release `<name_prefix>-<environment>-<release_suffix>` installed with a pinned chart version, atomic rollback, wait-for-ready and bounded history.

## What it creates

| Resource | Purpose |
|---|---|
| `helm_release` | One Helm release from `chart` in `repository` at the exact `chart_version`, with `atomic = true`, `cleanup_on_fail = true`, `wait = true`, `timeout` and `max_history` bounded, `values` YAML documents and typed `set_values` overrides. |

Minimum provider version: `hashicorp/helm ~> 2.0`. The provider installs charts using the caller's Kubernetes credentials; it does not install Helm or provision the cluster. Every chart object becomes part of Terraform state.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the release name. |
| `release_suffix` | `string` | `"app"` | DNS label appended to the derived release name. |
| `namespace` | `string` | n/a | Namespace the release is installed into. |
| `chart` | `string` | n/a | Chart name inside the repository, or a local path. |
| `repository` | `string` | `"https://charts.example.com"` | https chart repository URL; empty only for local charts. |
| `chart_version` | `string` | n/a | Exact chart version to install. |
| `values` | `list(string)` | `[]` | Additional YAML values documents merged over chart defaults. |
| `set_values` | `list(object({ name = string, value = string, type = optional(string, "string") }))` | `[]` | Individual `--set` overrides. |
| `create_namespace` | `bool` | `true` | Create the namespace when missing. |
| `atomic` | `bool` | `true` | Roll back on failed install or upgrade. |
| `wait` | `bool` | `true` | Wait for pods, PVCs and services to be ready. |
| `timeout` | `number` | `300` | Seconds to wait for readiness (60-3600). |
| `max_history` | `number` | `5` | Release revisions kept in history (1-20). |

## Outputs

| Name | Description |
|---|---|
| `release_name` | Name of the Helm release. |
| `release_namespace` | Namespace the release is installed into. |
| `release_status` | Status of the release after the last apply. |
| `chart_version` | Chart version installed. |

## Usage

```hcl
module "release" {
  source = "./modules/release"

  project       = "acme"
  environment   = "prod"
  name_prefix   = "acme-payments"
  release_suffix = "podinfo"
  namespace     = "acme-payments-prod-app"

  chart         = "podinfo"
  repository    = "https://stefanprodan.github.io/podinfo"
  chart_version = "6.7.1"

  set_values = [
    { name = "replicaCount", value = "3", type = "int" },
  ]
}
```

Always pin `chart_version`. Pull chart values into `values` or `set_values` instead of letting defaults drift between installs. A single release is limited to 1 MiB of rendered manifests in Helm 3; large charts need their values trimmed.

## Cost and cleanup

Costs come from the chart: workloads, load balancers and persistent volumes it creates. `terraform destroy` runs `helm uninstall` for the release; PersistentVolumeClaims created by the chart are deleted unless the chart keeps them. Namespaces created through `create_namespace` are not removed by destroy.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
