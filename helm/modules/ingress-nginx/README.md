# helm/ingress-nginx

Opinionated wrapper around the `ingress-nginx` chart: one pinned controller per cluster with a named IngressClass and Prometheus metrics enabled.

## What it creates

| Resource | Purpose |
|---|---|
| `helm_release` (through `../release`) | `ingress-nginx` release `<name_prefix>-<environment>-ingress` in namespace `<name_prefix>-<environment>-ingress`, setting `controller.replicaCount`, `controller.ingressClassResource.name` and `controller.metrics.enabled`. |

Minimum provider version: `hashicorp/helm ~> 2.0` (plus `hashicorp/helm ~> 2.0` for the nested `release` module). Install the controller once per cluster; one shared controller can serve every application namespace.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive release and namespace names. |
| `namespace` | `string` | `null` | Namespace for the controller; defaults to `<name_prefix>-<environment>-ingress`. |
| `ingress_class_name` | `string` | `"nginx"` | IngressClass created by the controller. |
| `controller_replicas` | `number` | `2` | Controller replicas (1-20). |
| `metrics_enabled` | `bool` | `true` | Expose Prometheus metrics. |
| `chart_version` | `string` | `"4.11.3"` | Exact ingress-nginx chart version. |
| `wait` | `bool` | `true` | Wait for pods and service readiness. |
| `timeout` | `number` | `600` | Seconds to wait (60-3600). |

## Outputs

| Name | Description |
|---|---|
| `release_name` | Name of the ingress-nginx Helm release. |
| `namespace` | Namespace that holds the ingress controller. |
| `ingress_class_name` | IngressClass served by the controller. |

## Usage

```hcl
module "ingress_nginx" {
  source = "./modules/ingress-nginx"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-platform"

  controller_replicas = 3
}
```

Application Ingress objects then reference `ingressClassName = "nginx"`.

## Cost and cleanup

The chart creates a controller Deployment and a Service. On most cloud clusters the default `LoadBalancer` Service provisions a billable cloud load balancer; switch the chart's `controller.service.type` (not exposed here) to `ClusterIP` or NodePort to avoid it. `terraform destroy` uninstalls the release; the namespace created by Helm may need `kubectl delete namespace` afterwards.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
