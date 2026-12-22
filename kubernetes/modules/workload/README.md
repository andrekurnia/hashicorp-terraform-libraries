# kubernetes/workload

Hardened stateless workload: a Deployment with probes, resource limits and a non-root read-only security context, plus a Service in front of it.

## What it creates

| Resource | Purpose |
|---|---|
| `kubernetes_deployment_v1` | Deployment `<name_prefix>-<environment>-<workload_suffix>` with `replicas`, RollingUpdate strategy, readiness and liveness HTTP probes, CPU and memory requests/limits, `runAsNonRoot`, `allowPrivilegeEscalation = false`, dropped capabilities, `seccompProfile: RuntimeDefault`, an `emptyDir` mounted at `/tmp` and `read_only_root_filesystem` defaulting to `true`. |
| `kubernetes_service_v1` | Service with the same name, `ClusterIP` by default, selecting the pods on their `app` label and mapping `service_port` to the container's `http` port. |

Minimum provider version: `hashicorp/kubernetes ~> 2.0`. The default image `nginxinc/nginx-unprivileged:1.27-alpine` listens on 8080 as a non-root user, which matches the default security context.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every label set. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the workload names. |
| `namespace` | `string` | n/a | Existing namespace that holds the objects. |
| `workload_suffix` | `string` | `"app"` | DNS label appended to the derived workload name. |
| `image` | `string` | `"nginxinc/nginx-unprivileged:1.27-alpine"` | Container image with an explicit tag. |
| `replicas` | `number` | `2` | Desired number of pod replicas (1-50). |
| `container_port` | `number` | `8080` | Port the container listens on. |
| `service_port` | `number` | `80` | Port exposed by the Service. |
| `service_type` | `string` | `"ClusterIP"` | One of `ClusterIP`, `NodePort`, `LoadBalancer`. |
| `env_vars` | `map(string)` | `{}` | Plain environment variables. Never put secrets here. |
| `cpu_request` | `string` | `"100m"` | CPU request. |
| `cpu_limit` | `string` | `"500m"` | CPU limit. |
| `memory_request` | `string` | `"128Mi"` | Memory request. |
| `memory_limit` | `string` | `"256Mi"` | Memory limit. |
| `read_only_root_filesystem` | `bool` | `true` | Mount the container root filesystem read-only. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `deployment_name` | Name of the created Deployment. |
| `service_name` | Name of the created Service. |
| `service_port` | Port exposed by the Service. |

## Usage

```hcl
module "workload" {
  source = "./modules/workload"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-payments"
  namespace   = "acme-payments-prod-app"

  image    = "ghcr.io/example-org/payments-api:1.4.2"
  replicas = 3
}
```

The container must run as UID 101 (or accept any non-root UID), listen on `container_port` and answer `GET /` with a 2xx status, otherwise the probes restart it. Set `read_only_root_filesystem = false` only for images that write outside `/tmp`.

## Cost and cleanup

Billed by the cluster's worker nodes; this module only requests CPU and memory (use the `namespace` module quota to cap totals). `terraform destroy` deletes the Service and Deployment; pods terminate during rollout of the deletion.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
