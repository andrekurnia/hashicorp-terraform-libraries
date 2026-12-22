# helm/release - basic example

Installs the `ingress-nginx` chart (`4.11.3`) from its public repository as release `acme-demo-dev-ingress` in namespace `acme-demo-dev-ingress`, with one controller replica.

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
helm list -n "$(terraform output -raw release_namespace)" --versions
helm status "$(terraform output -raw release_name)" -n "$(terraform output -raw release_namespace)" | head -n 6
kubectl get deployment,service -n "$(terraform output -raw release_namespace)"
```

Expected outputs:

- `release_name` - `acme-demo-dev-ingress`
- `release_namespace` - `acme-demo-dev-ingress`
- `release_status` - `deployed`
- `chart_version` - `4.11.3`

`helm list` shows revision `1` with status `deployed`, and the namespace holds one controller Deployment with a ready pod.

## Destroy / cost

The chart creates a controller Deployment, Service and (on cloud clusters) possibly a load balancer Service, which can bill hourly; a ClusterIP service only uses node capacity. `terraform destroy` uninstalls the release; namespace `acme-demo-dev-ingress` may remain and can be deleted with `kubectl delete namespace`.

Back to the module: [../../README.md](../../README.md)
