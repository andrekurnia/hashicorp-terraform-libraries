# kubernetes/app-platform - application platform example

Composes the `namespace`, `rbac` and `workload` modules into one root: namespace `acme-demo-dev-app` with a quota (`20` pods, `2` CPU, `2Gi`) and a LimitRange, a read-only ServiceAccount `acme-demo-dev-app` with a namespaced Role for pods and configmaps, and Deployment plus Service `acme-demo-dev-app` running `nginxinc/nginx-unprivileged:1.27-alpine`.

## What it creates

| Layer | Resources |
|---|---|
| Namespace | `acme-demo-dev-app`, ResourceQuota `acme-demo-dev-app-quota`, LimitRange `acme-demo-dev-app-limits`. |
| Identity | ServiceAccount, Role and RoleBinding `acme-demo-dev-app` (get/list/watch on pods and configmaps). |
| Workload | Deployment `acme-demo-dev-app` (2 replicas, read-only root filesystem, non-root UID 101) and Service `acme-demo-dev-app` on port 80. |

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# point kubeconfig_path at a cluster you are allowed to change
terraform init
terraform plan
terraform apply
```

## Verify

```bash
NS="$(terraform output -raw namespace_name)"
kubectl get namespace,resourcequota,limitrange,serviceaccount,role,rolebinding,deployment,service -n "$NS"
kubectl rollout status "deployment/$(terraform output -raw deployment_name)" -n "$NS"
kubectl port-forward -n "$NS" "service/$(terraform output -raw service_name)" 8080:80 &
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/
kill %1
```

Expected outputs:

- `namespace_name` - `acme-demo-dev-app`
- `service_account_name` - `acme-demo-dev-app`
- `role_name` - `acme-demo-dev-app`
- `deployment_name` - `acme-demo-dev-app`
- `service_name` - `acme-demo-dev-app`
- `service_port` - `80`

The same name appears on every object on purpose: the namespace scopes them. Two pods become Ready and `curl` prints `200`.

## Destroy / cost

Pods use the worker node capacity you already pay for. `terraform destroy` removes the Deployment, Service, RBAC objects, quota, LimitRange and namespace together.

See [M1.4](../../../use-cases/mid/M1.4-kubernetes-app-platform.md) for the guided walkthrough.
