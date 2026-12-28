# kubernetes/network-policy - basic example

Creates namespace `acme-demo-dev-app` and four NetworkPolicies inside it: deny all ingress, deny all egress, allow DNS (UDP/TCP 53 to `kube-system`) and allow TCP 8080 from the namespace itself. The cluster CNI must enforce NetworkPolicy (Calico, Cilium, kind with a policy-capable CNI, or a managed cluster with network policy enabled).

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# point kubeconfig_path at a cluster you are allowed to change (kind, minikube or a lab cluster)
terraform init
terraform plan
terraform apply
```

`plan` shows 1 namespace and 4 NetworkPolicies to add.

## Verify

```bash
NS="$(terraform output -raw namespace_name)"
kubectl get networkpolicy -n "$NS"
kubectl describe networkpolicy "$(terraform output -raw deny_ingress_policy_name)" -n "$NS"
kubectl describe networkpolicy "$(terraform output -raw dns_egress_policy_name)" -n "$NS"
```

Expected outputs:

- `namespace_name` - `acme-demo-dev-app`
- `deny_ingress_policy_name` - `acme-demo-dev-deny-ingress`
- `deny_egress_policy_name` - `acme-demo-dev-deny-egress`
- `dns_egress_policy_name` - `acme-demo-dev-allow-dns-egress`
- `allow_ingress_policy_names` - map with key `web` mapped to `acme-demo-dev-allow-web`
- `policy_names` - `["acme-demo-dev-deny-ingress", "acme-demo-dev-deny-egress", "acme-demo-dev-allow-dns-egress"]`

The deny policy selects every pod (`PodSelector: All pods`) with policy type `Ingress`; the DNS policy shows egress to port 53 UDP/TCP only.

## Destroy / cost

NetworkPolicies and the namespace are free. `terraform destroy` deletes the namespace, the policies and anything else you placed inside it. Removing only the policies re-opens traffic to every pod in the namespace.
