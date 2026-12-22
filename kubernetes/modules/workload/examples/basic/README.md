# kubernetes/workload - basic example

Creates namespace `acme-demo-dev-app` and runs `nginxinc/nginx-unprivileged:1.27-alpine` as Deployment `acme-demo-dev-app` behind Service `acme-demo-dev-app` (port 80 -> container port 8080), with probes, limits, a non-root read-only security context and an `emptyDir` at `/tmp`.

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
kubectl rollout status "deployment/$(terraform output -raw deployment_name)" -n "$NS"
kubectl get pods,service -n "$NS" -o wide
kubectl port-forward -n "$NS" "service/$(terraform output -raw service_name)" 8080:80 &
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/
kubectl exec -n "$NS" "deployment/$(terraform output -raw deployment_name)" -- id
```

Expected outputs:

- `namespace_name` - `acme-demo-dev-app`
- `deployment_name` - `acme-demo-dev-app`
- `service_name` - `acme-demo-dev-app`
- `service_port` - `80`

The rollout reports 2 ready pods, `curl` prints `200`, and `id` shows `uid=101` rather than root. Stop the port-forward with `kill %1` when done.

## Destroy / cost

Pods consume the cluster's node capacity; the workload itself adds no separate bill. `terraform destroy` removes the Deployment, Service and namespace.

Back to the module: [../../README.md](../../README.md)
