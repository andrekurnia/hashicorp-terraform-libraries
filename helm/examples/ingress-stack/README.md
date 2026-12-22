# helm/ingress-stack - ingress and certificate stack example

Composes `ingress-nginx` and `cert-manager` in one root: release `acme-demo-dev-ingress` (IngressClass `nginx`, 2 controller replicas, metrics on) and release `acme-demo-dev-cert-manager` (CRDs installed, one controller replica), each in its own `acme-demo-dev-*` namespace.

## What it creates

| Layer | Resources |
|---|---|
| Ingress | `helm_release` `acme-demo-dev-ingress` from chart `ingress-nginx` `4.11.3`, IngressClass `nginx`. |
| Certificates | `helm_release` `acme-demo-dev-cert-manager` from chart `cert-manager` `v1.16.2` with `cert-manager.io` CRDs. |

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
helm list -A --filter '^acme-demo-dev-' --versions
kubectl get ingressclass "$(terraform output -raw ingress_class_name)"
kubectl get crd certificates.cert-manager.io issuers.cert-manager.io clusterissuers.cert-manager.io
kubectl get pods -n "$(terraform output -raw ingress_namespace)"
kubectl get pods -n "$(terraform output -raw cert_manager_namespace)"
```

Expected outputs:

- `ingress_release_name` - `acme-demo-dev-ingress`
- `ingress_namespace` - `acme-demo-dev-ingress`
- `ingress_class_name` - `nginx`
- `cert_manager_release_name` - `acme-demo-dev-cert-manager`
- `cert_manager_namespace` - `acme-demo-dev-cert-manager`
- `cert_manager_chart_version` - `v1.16.2`

Both releases report `deployed`; the ingress controller and the three cert-manager Deployments have ready pods. With a ClusterIssuer added later, an Ingress annotated `cert-manager.io/cluster-issuer` and `ingressClassName: nginx` gets a certificate.

## Destroy / cost

The ingress `LoadBalancer` Service is the main cost driver on cloud clusters, plus worker node capacity for four controller pods. `terraform destroy` uninstalls both releases; uninstalling cert-manager also deletes its CRDs and every Certificate or Issuer object in the cluster. Delete the two namespaces manually if they remain.

See [M1.5](../../../use-cases/mid/M1.5-helm-ingress-and-certificates.md) for the guided walkthrough.
