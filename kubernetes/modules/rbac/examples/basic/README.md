# kubernetes/rbac - basic example

Creates namespace `acme-demo-dev-app`, then a ServiceAccount `acme-demo-dev-app`, a Role that only allows `get`, `list` and `watch` on pods and configmaps, and a RoleBinding that grants it to the ServiceAccount.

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
kubectl get serviceaccount,role,rolebinding -n "$NS"
kubectl describe role "$(terraform output -raw role_name)" -n "$NS"
kubectl auth can-i list pods -n "$NS" --as="system:serviceaccount:${NS}:$(terraform output -raw service_account_name)"
kubectl auth can-i delete pods -n "$NS" --as="system:serviceaccount:${NS}:$(terraform output -raw service_account_name)"
```

Expected outputs:

- `namespace_name` - `acme-demo-dev-app`
- `service_account_name` - `acme-demo-dev-app`
- `role_name` - `acme-demo-dev-app`
- `role_binding_name` - `acme-demo-dev-app`

The first `can-i` answers `yes`; the second answers `no`, which confirms the Role is namespaced and read-only.

## Destroy / cost

Free. `terraform destroy` removes the RoleBinding, Role and ServiceAccount. The example also created the namespace through the `namespace` module, so destroying this root removes that namespace too.

Back to the module: [../../README.md](../../README.md)
