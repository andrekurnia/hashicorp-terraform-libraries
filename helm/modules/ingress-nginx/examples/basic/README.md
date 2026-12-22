# helm/ingress-nginx - basic example

Installs the `ingress-nginx` chart (`4.11.3`) as release `acme-demo-dev-ingress` in namespace `acme-demo-dev-ingress` with one controller replica, the `nginx` IngressClass and metrics enabled.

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
kubectl get ingressclass "$(terraform output -raw ingress_class_name)"
kubectl get deployment,service -n "$(terraform output -raw namespace)"
```

Expected outputs:

- `release_name` - `acme-demo-dev-ingress`
- `namespace` - `acme-demo-dev-ingress`
- `ingress_class_name` - `nginx`

`kubectl get ingressclass nginx` reports the controller as the default handler only if you set the chart's default-class option; the class itself exists and is accepted by Ingress objects either way.

## Destroy / cost

The controller Deployment uses worker nodes; on cloud clusters its `LoadBalancer` Service provisions a billable load balancer. `terraform destroy` uninstalls the release; delete namespace `acme-demo-dev-ingress` manually if it remains.

Back to the module: [../../README.md](../../README.md)
