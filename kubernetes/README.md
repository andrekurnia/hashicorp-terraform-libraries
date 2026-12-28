# kubernetes

Reusable Terraform modules, runnable examples and a provider guide for Kubernetes objects (`hashicorp/kubernetes ~> 2.0`).

## What it manages

| Area | Modules |
|---|---|
| Namespaces | Namespace with standard labels, optional ResourceQuota and LimitRange. |
| Identity | Least-privilege ServiceAccount with a namespaced Role and RoleBinding. |
| Network | Default-deny NetworkPolicies (ingress and optional egress), DNS egress allowance and keyed allow-ingress policies. |
| Workloads | Hardened Deployment with probes and limits, plus a Service in front of it. |

The `examples/app-platform` root composes namespace, RBAC and workload modules into one root.

Provider version note: this pack pins `~> 2.0`. The provider only talks to the Kubernetes API using credentials from your kubeconfig or an in-cluster token; it never provisions clusters. Use a dedicated cluster module or your cloud provider's managed Kubernetes service for the cluster itself.

## Authentication

Never commit kubeconfig files or long-lived service account tokens. Pick one of these short-lived sources:

- **Local development:** the kubeconfig written by `kind`, `minikube`, or `gcloud container clusters get-credentials` / `aws eks update-kubeconfig` / `az aks get-credentials`, which normally carries a short-lived exec credential plugin.
- **CI / GitHub Actions:** request a short-lived token with your cloud OIDC integration (for example `aws-actions/configure-aws-credentials` with `eks:getToken`, `google-github-actions/get-gke-credentials`, or `azure/login` plus `az aks get-credentials`), point `config_path` at the generated kubeconfig, and scope the deploy identity with Kubernetes RBAC.
- **In-cluster:** a Pod Identity or Workload Identity service account whose token is read from the mounted projected volume.

Use `kubernetes` for individual objects and `kubectl`-style server-side apply only when you deliberately want it; do not manage the same object from two tools.

## Context and naming conventions

- The provider block lives at the root (`config_path = var.kubeconfig_path`); modules never configure a provider or hardcode a cluster context. Pass `config_context` if your kubeconfig holds several clusters.
- Object names derive from `name_prefix` and `environment`: namespace `<name_prefix>-<environment>-<suffix>`. Inside a namespace the same short name is reused for ServiceAccount, Role, RoleBinding, Deployment and Service because the namespace scopes them.
- Every labelable object gets `project`, `environment`, `managed_by = "terraform"`. Pass `labels` to add or override keys. Selectors only use the `app` label so extra labels never change pod selectors.
- The workload module assumes a non-root image (default `nginxinc/nginx-unprivileged:1.27-alpine`, UID 101, port 8080) and a read-only root filesystem with `/tmp` writable through an `emptyDir`.

## Modules

| Module | Purpose | README |
|---|---|---|
| `namespace` | Namespace with standard labels, optional ResourceQuota and LimitRange. | [modules/namespace](modules/namespace/README.md) |
| `rbac` | ServiceAccount, namespaced Role with explicit rules and RoleBinding. | [modules/rbac](modules/rbac/README.md) |
| `network-policy` | Default-deny ingress/egress policies, DNS egress rule and keyed allow-ingress policies. | [modules/network-policy](modules/network-policy/README.md) |
| `workload` | Hardened Deployment, probes, limits and Service. | [modules/workload](modules/workload/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `namespace` basic | Namespace with quota and LimitRange. | [modules/namespace/examples/basic](modules/namespace/examples/basic/README.md) |
| `rbac` basic | Namespace plus a read-only ServiceAccount and Role. | [modules/rbac/examples/basic](modules/rbac/examples/basic/README.md) |
| `network-policy` basic | Namespace with default-deny ingress/egress, DNS egress and one allow rule. | [modules/network-policy/examples/basic](modules/network-policy/examples/basic/README.md) |
| `workload` basic | Namespace plus a hardened nginx Deployment and Service. | [modules/workload/examples/basic](modules/workload/examples/basic/README.md) |
| `app-platform` | Namespace + RBAC + workload in one root. | [examples/app-platform](examples/app-platform/README.md) |

## Before you apply

- [ ] `kubectl config current-context` shows the intended cluster and `kubectl auth can-i create namespaces` answers `yes` (or your cluster-scoped permissions cover the objects in the root).
- [ ] kubeconfig credentials are short-lived and not committed; `kubeconfig_path` points to a file outside the repository.
- [ ] The target cluster runs Kubernetes 1.25 or newer (the security context relies on `seccompProfile: RuntimeDefault`, not the deprecated annotation).
- [ ] The image accepts the default non-root UID 101, or you changed `read_only_root_filesystem`, `run_as_user` inputs accordingly.
- [ ] Remote state configured for shared clusters; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: pods consume worker node capacity; deleting a namespace deletes everything inside it, including objects not managed by Terraform.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. The `s3`, `azurerm` and `gcs` blocks in [terraform-core/backend.tf.example](../terraform-core/backend.tf.example) also work unchanged.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `config_path ... no such file` | Kubeconfig missing or not generated. | Export a fresh kubeconfig (`kind export kubeconfig`, cloud CLI `get-credentials`), or set `kubeconfig_path` in `terraform.tfvars`. |
| `Unauthorized` or `credentials expired` | Exec credential plugin returned an expired token. | Re-authenticate with the cloud CLI or identity provider, then retry. |
| `namespaces is forbidden` | Caller lacks RBAC on the cluster. | Bind a Role/ClusterRole to your user or the CI identity for the namespaces you own. |
| Pods `CrashLoopBackOff` | Image writes outside `/tmp`, runs as a different UID, or listens on another port. | Set `read_only_root_filesystem = false` only if unavoidable; adjust the image and `container_port`/`run_as_user` inputs. |
| `provider.kubernetes: exec plugin ... not found` | kubeconfig references a CLI (`aws`, `gcloud`, `az`) that is not on PATH. | Install and authenticate the CLI, or use the in-cluster token. |
| `resource ... already exists` | Objects were created outside Terraform. | Import them (`terraform import`) or remove the manual object; do not delete blindly. |
| Probes keep failing on `/` | Application does not answer `GET /` with 2xx. | Change the image or extend the probes for its health endpoint. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`), keeping `project`, `environment`, `name_prefix` and `labels`.
- Add `tests/<name>.tftest.hcl` with `mock_provider "kubernetes" {}` for plan-time behaviour and variable validation; `terraform test` runs them without a cluster (see `modules/network-policy/tests/` for an example).
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [app-platform](examples/app-platform/README.md) does.
- For Helm-managed charts use the [helm](../helm/README.md) folder; for cluster provisioning use your cloud provider's folder ([aws](../aws/README.md), [azure](../azure/README.md), [gcp](../gcp/README.md)).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
