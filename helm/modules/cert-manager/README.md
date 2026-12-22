# helm/cert-manager

Installs the cert-manager controller chart with its CRDs so Ingress and Gateway certificates can be issued automatically.

## What it creates

| Resource | Purpose |
|---|---|
| `helm_release` (through `../release`) | `cert-manager` release `<name_prefix>-<environment>-cert-manager` in namespace `<name_prefix>-<environment>-cert-manager`, setting `crds.enabled` from `install_crds` and `replicaCount` from `controller_replicas`. |

Minimum provider version: `hashicorp/helm ~> 2.0`. The chart installs the controller, webhook and cainjector plus the `cert-manager.io` CustomResourceDefinitions when `install_crds = true`. ClusterIssuer and Issuer objects are cluster-scoped resources the chart does not create; add them as a separate root once your ACME account or internal CA details are decided.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive release and namespace names. |
| `namespace` | `string` | `null` | Namespace for cert-manager; defaults to `<name_prefix>-<environment>-cert-manager`. |
| `install_crds` | `bool` | `true` | Install the cert-manager CRDs with the chart. |
| `controller_replicas` | `number` | `1` | Controller replicas (1-10). |
| `chart_version` | `string` | `"v1.16.2"` | Exact cert-manager chart version. |
| `wait` | `bool` | `true` | Wait for the controller pods to be ready. |
| `timeout` | `number` | `300` | Seconds to wait (60-3600). |

## Outputs

| Name | Description |
|---|---|
| `release_name` | Name of the cert-manager Helm release. |
| `namespace` | Namespace that holds cert-manager. |
| `chart_version` | Chart version installed. |

## Usage

```hcl
module "cert_manager" {
  source = "./modules/cert-manager"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-platform"
}
```

Install cert-manager once per cluster before any `Certificate` or `Ingress` that references `cert-manager.io/cluster-issuer` annotations.

## Cost and cleanup

The controller, webhook and cainjector pods use worker node capacity; issuing certificates from a public ACME CA is free, internal CAs depend on your PKI. `terraform destroy` uninstalls the release. Uninstalling a chart that installed its CRDs also deletes the CRD objects, and with them every Certificate, Issuer and Challenge object cluster-wide; keep `install_crds = false` on shared clusters where another owner manages the CRDs.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
