# kubernetes/rbac

Least-privilege namespaced identity: a ServiceAccount, a Role with the rules you pass and a RoleBinding that ties them together.

## What it creates

| Resource | Purpose |
|---|---|
| `kubernetes_service_account_v1` | ServiceAccount `<name_prefix>-<environment>-<account_suffix>` with token automount disabled. |
| `kubernetes_role_v1` | Namespaced Role with exactly the rules in `role_rules`. |
| `kubernetes_role_binding_v1` | RoleBinding granting that Role to that ServiceAccount in the same namespace. |

Minimum provider version: `hashicorp/kubernetes ~> 2.0`. Nothing here is cluster-scoped: no ClusterRole, no cluster-admin, no secrets.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every label set. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the identity names. |
| `namespace` | `string` | n/a | Existing namespace that holds the objects. |
| `account_suffix` | `string` | `"app"` | DNS label appended to the derived identity name. |
| `role_rules` | `list(object({ api_groups = list(string), resources = list(string), verbs = list(string) }))` | n/a | Rules granted by the namespaced Role. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `service_account_name` | Name of the created ServiceAccount. |
| `role_name` | Name of the namespaced Role. |
| `role_binding_name` | Name of the RoleBinding. |

## Usage

```hcl
module "rbac" {
  source = "./modules/rbac"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-payments"
  namespace   = "acme-payments-prod-app"

  role_rules = [
    {
      api_groups = [""]
      resources  = ["configmaps"]
      verbs      = ["get", "list", "watch"]
    }
  ]
}
```

Keep `role_rules` minimal: prefer `get`, `list`, `watch` and name specific resource kinds instead of `"*"`.

## Cost and cleanup

Free. `terraform destroy` deletes the RoleBinding, Role and ServiceAccount; their rights disappear with them. The namespace itself is owned by whoever created it.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
