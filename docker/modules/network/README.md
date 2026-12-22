# docker/network

User-defined Docker network `<name_prefix>-<environment>-<network_suffix>` with standard labels, an explicit driver and optional internal-only isolation.

## What it creates

| Resource | Purpose |
|---|---|
| `docker_network` | Network with `driver` (default `bridge`), `internal` flag and labels `project`, `environment`, `managed_by` plus `labels`. |

Minimum provider version: `kreuzwerker/docker ~> 3.0`. A user-defined bridge network gives containers DNS-based name resolution, which the default `bridge` network does not.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the network name. |
| `network_suffix` | `string` | `"app"` | Suffix appended to the derived name. |
| `driver` | `string` | `"bridge"` | One of `bridge`, `overlay`, `macvlan`. |
| `internal` | `bool` | `false` | Restrict the network to containers on it. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `network_id` | ID of the Docker network. |
| `network_name` | Name of the Docker network. |

## Usage

```hcl
module "network" {
  source = "./modules/network"

  project     = "acme"
  environment = "dev"
  name_prefix = "acme-shop"
}
```

Set `internal = true` for a database-only network; containers attached only to an internal network cannot reach the internet.

## Cost and cleanup

Free. Docker refuses to remove a network while containers are attached, so destroy the containers first or destroy them in the same root.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
