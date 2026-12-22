# helm

Reusable Terraform modules, runnable examples and a provider guide for Helm releases (`hashicorp/helm ~> 2.0`).

## What it manages

| Area | Modules |
|---|---|
| Releases | Generic release with pinned chart version, atomic rollback, wait and bounded history. |
| Ingress | `ingress-nginx` controller wrapper with IngressClass and metrics. |
| Certificates | `cert-manager` wrapper installing the controller chart and CRDs. |

The `examples/ingress-stack` root installs both cluster add-ons into their own namespaces.

Provider version note: this pack pins `~> 2.0` and the `kubernetes { config_path = ... }` provider block syntax. Helm provider 3.x changes the block to an argument (`kubernetes = {}`); upgrade deliberately and re-run `terraform validate` on every root. The provider installs charts into an existing cluster; it does not run the `helm` CLI or create clusters.

## Authentication

The Helm provider reuses the Kubernetes credentials in your kubeconfig; there is no separate Helm credential. Never commit kubeconfig files.

- **Local development:** kubeconfig from `kind`, `minikube`, or your cloud CLI (`gcloud container clusters get-credentials`, `aws eks update-kubeconfig`, `az aks get-credentials`); the exec plugin supplies short-lived tokens.
- **CI / GitHub Actions:** generate a short-lived kubeconfig through your cloud OIDC login step (`google-github-actions/get-gke-credentials`, `aws-actions/configure-aws-credentials` + `aws eks update-kubeconfig`, `azure/login` + `az aks get-credentials`), then point `kubeconfig_path` at it.
- **Least privilege:** the identity needs permission to create the chart's objects in the target namespace and, for cluster add-ons like ingress-nginx and cert-manager, cluster-scoped RBAC such as `create` on `clusterroles`, `clusterrolebindings`, `customresourcedefinitions` and admission webhooks. Do not reuse a personal cluster-admin kubeconfig in pipelines.

## Release and naming conventions

- Provider block lives at the root (`kubernetes { config_path = var.kubeconfig_path }`); modules never configure a provider.
- Release names derive from `name_prefix` and `environment`: `<name_prefix>-<environment>-<release_suffix>`. The ingress and cert-manager wrappers default their namespace to `<name_prefix>-<environment>-ingress` and `<name_prefix>-<environment>-cert-manager`.
- Always pin `chart_version`; floating versions make `terraform apply` non-reproducible and bypass review.
- Prefer a few typed `set_values` entries or a `values` YAML document over hundreds of overrides. `helm_release` stores its configuration in state, not in labels; chart-level labels come from the chart.
- Install ingress-nginx and cert-manager once per cluster through a platform root; application roots should only install application releases.

## Modules

| Module | Purpose | README |
|---|---|---|
| `release` | Generic Helm release with pinned version, atomic rollback, wait and history limit. | [modules/release](modules/release/README.md) |
| `ingress-nginx` | ingress-nginx controller wrapper with IngressClass and metrics. | [modules/ingress-nginx](modules/ingress-nginx/README.md) |
| `cert-manager` | cert-manager wrapper with CRD installation and replica count. | [modules/cert-manager](modules/cert-manager/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `release` basic | Ingress-nginx chart through the generic release module. | [modules/release/examples/basic](modules/release/examples/basic/README.md) |
| `ingress-nginx` basic | Controller wrapper with one replica. | [modules/ingress-nginx/examples/basic](modules/ingress-nginx/examples/basic/README.md) |
| `cert-manager` basic | cert-manager chart with CRDs. | [modules/cert-manager/examples/basic](modules/cert-manager/examples/basic/README.md) |
| `ingress-stack` | ingress-nginx plus cert-manager in one root. | [examples/ingress-stack](examples/ingress-stack/README.md) |

## Before you apply

- [ ] `kubectl config current-context` shows the intended cluster; `helm version` works locally if you want to inspect releases with the CLI.
- [ ] The caller may create namespaces, Deployments, Services and for cluster add-ons ClusterRoles and CRDs.
- [ ] Chart repositories are reachable over HTTPS; corporate proxies need `HTTPS_PROXY` set for the Terraform process.
- [ ] `chart_version` values are pinned and reviewed; chart values in the root match the cluster's conventions.
- [ ] Remote state configured for shared clusters; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: `LoadBalancer` Services provision cloud load balancers; destroying a chart that installed CRDs removes those CRDs and their custom resources.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. Any state backend works; see [terraform-core/backend.tf.example](../terraform-core/backend.tf.example).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Kubernetes cluster unreachable` or `no such file` | Kubeconfig missing, wrong path, or expired exec credentials. | Point `kubeconfig_path` at a fresh kubeconfig and re-authenticate the cloud CLI. |
| `chart ... not found` or `failed to download` | Wrong chart name, unreachable repository URL, or wrong `chart_version`. | Check the repository (`helm repo add` in a scratch shell only to inspect), fix `chart` or `chart_version`. |
| `cannot re-use a name that is still in use` | A release exists outside Terraform state. | Import it (`terraform import module.x.helm_release.this <namespace>/<name>`) or choose a new name. |
| `context deadline exceeded` during apply | Readiness wait exceeded `timeout` (often a pending `LoadBalancer`). | Inspect pods and events with `kubectl describe`, fix the cause, then raise `timeout` if it is only slowness. |
| `another operation ... in progress` | A previous Helm operation was interrupted. | Wait for it to finish or roll back with the Helm CLI, then retry. |
| `error validating data: unknown field` | Chart version incompatible with the cluster's Kubernetes version. | Pick a chart version that supports your cluster version. |
| `namespaces is forbidden` or `clusterroles is forbidden` | Deploy identity lacks RBAC. | Grant a Role in the target namespace, plus cluster-scoped roles for add-ons. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`). Prefer thin wrappers that call `../release` so version pinning, atomic rollback and history limits stay consistent.
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [ingress-stack](examples/ingress-stack/README.md) does.
- For raw Kubernetes objects next to charts use the [kubernetes](../kubernetes/README.md) folder; for clusters use [aws](../aws/README.md), [azure](../azure/README.md) or [gcp](../gcp/README.md).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
