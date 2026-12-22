# helm/cert-manager - basic example

Installs the `cert-manager` chart (`v1.16.2`) with CRDs as release `acme-demo-dev-cert-manager` in namespace `acme-demo-dev-cert-manager`.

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
helm list -n "$(terraform output -raw namespace)" --versions
kubectl get crd certificates.cert-manager.io
kubectl get deployment -n "$(terraform output -raw namespace)"
```

Expected outputs:

- `release_name` - `acme-demo-dev-cert-manager`
- `namespace` - `acme-demo-dev-cert-manager`
- `chart_version` - `v1.16.2`

Three Deployments (`cert-manager`, `cert-manager-cainjector`, `cert-manager-webhook`) become Available, and the `certificates.cert-manager.io` CRD exists.

## Destroy / cost

Pods use worker node capacity; public ACME certificates are free. `terraform destroy` uninstalls the release. Because the chart installed the CRDs, uninstall also deletes all cert-manager custom resources in the cluster; use `install_crds = false` on clusters where CRDs must survive.

Back to the module: [../../README.md](../../README.md)
