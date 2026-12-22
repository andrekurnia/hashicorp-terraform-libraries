# docker/container

Runs one pinned container `<name_prefix>-<environment>-<container_suffix>`: pulls the image, joins existing networks, publishes ports, passes plain environment variables, mounts host paths and adds an optional healthcheck.

## What it creates

| Resource | Purpose |
|---|---|
| `docker_image` | Image reference with `keep_locally = true` so an already-pulled image is reused and kept on destroy. |
| `docker_container` | Container named `<name_prefix>-<environment>-<container_suffix>` with restart policy `unless-stopped`, TCP port mappings, environment variables, `networks_advanced` attachments, bind `mounts`, optional `healthcheck`, optional memory limit and standard labels. |

Minimum provider version: `kreuzwerker/docker ~> 3.0`. The module never mounts the Docker socket into the container and never uses privileged mode.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the container name. |
| `container_suffix` | `string` | `"app"` | Suffix appended to the derived name. |
| `image` | `string` | n/a | Container image with an explicit tag. |
| `restart_policy` | `string` | `"unless-stopped"` | One of `no`, `always`, `on-failure`, `unless-stopped`. |
| `ports` | `list(object({ internal = number, external = number }))` | `[]` | Published TCP port pairs. |
| `env` | `map(string)` | `{}` | Plain environment variables. Never put secrets here. |
| `networks` | `list(string)` | `[]` | Existing Docker networks to join. |
| `mounts` | `list(object({ host_path = string, container_path = string, read_only = optional(bool, false) }))` | `[]` | Bind mounts into the container. |
| `healthcheck` | `object({ test = list(string), interval = optional(string), timeout = optional(string), retries = optional(number), start_period = optional(string) })` | `null` | Optional healthcheck. |
| `memory_limit_mb` | `number` | `0` | Memory limit in MB; `0` leaves it unlimited. |
| `labels` | `map(string)` | `{}` | Extra labels merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `container_id` | ID of the Docker container. |
| `container_name` | Name of the Docker container. |
| `image_id` | ID of the Docker image used. |

## Usage

```hcl
module "web" {
  source = "./modules/container"

  project         = "acme"
  environment     = "dev"
  name_prefix     = "acme-shop"
  container_suffix = "web"
  image           = "nginx:1.27-alpine"
  networks        = [module.network.network_name]

  ports = [{ internal = 80, external = 8080 }]
  env   = { APP_ENV = "dev" }

  healthcheck = {
    test = ["CMD-SHELL", "wget -q -O /dev/null http://127.0.0.1/ || exit 1"]
  }
}
```

Secrets belong in Docker secrets, a secrets manager or a `.env` file read outside Terraform; anything in `env` ends up in state and `docker inspect`.

## Cost and cleanup

Containers are free beyond the Docker host they run on. `terraform destroy` removes the container but keeps the image because `keep_locally = true`; delete it with `docker image rm <image>` if you no longer need it.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
