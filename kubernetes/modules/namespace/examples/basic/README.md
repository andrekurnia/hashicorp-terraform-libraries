# kubernetes/namespace - basic example

Creates namespace `acme-demo-dev-app` with a ResourceQuota (`20` pods, `2` CPU, `2Gi` memory) and a LimitRange that defaults every container to `500m` CPU and `512Mi` memory.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# point kubeconfig_path at a cluster you are allowed to change (kind, minikube or a lab cluster)
terraform init
terraform plan
terraform apply
```

## Verify

```bash
kubectl get namespace "$(terraform output -raw namespace_name)" --show-labels
kubectl get resourcequota,limitrange -n "$(terraform output -raw namespace_name)"
kubectl describe namespace "$(terraform output -raw namespace_name)" | grep -A 3 ResourceQuota
```

Expected outputs:

- `namespace_name` - `acme-demo-dev-app`
- `resource_quota_name` - `acme-demo-dev-app-quota`
- `limit_range_name` - `acme-demo-dev-app-limits`

The namespace labels include `project=demo`, `environment=dev` and `managed_by=terraform`.

## Destroy / cost

The namespace and its guardrails are free. `terraform destroy` deletes the namespace, which also removes anything else you created inside it.

Back to the module: [../../README.md](../../README.md)
