# docker

Reusable Terraform modules, runnable examples and a provider guide for local Docker resources (`kreuzwerker/docker ~> 3.0`).

## What it manages

| Area | Modules |
|---|---|
| Networks | User-defined Docker network with driver, internal-only option and labels. |
| Containers | Pinned container with ports, environment, networks, bind mounts, healthcheck and memory limit. |
| Images | Local image build from a Dockerfile with tagged name and build arguments. |

The `examples/web-stack` root runs nginx and redis on one bridge network.

Provider version note: this pack pins `~> 3.0`. Newer majors (4.x) exist and include breaking schema changes; upgrade one major at a time with `terraform init -upgrade` and `terraform validate` on every root after reading the provider upgrade guide. The provider manages containers on a Docker daemon; for Kubernetes use [kubernetes](../kubernetes/README.md) or [helm](../helm/README.md).

## Authentication

The provider talks to the Docker Engine API on `docker_host`. Guard that endpoint:

- **Local development:** the default Unix socket `unix:///var/run/docker.sock` (macOS/Linux) or named pipe `npipe:////./pipe/docker_engine` (Windows). Your user must be in the `docker` group or use Docker Desktop.
- **Remote daemons:** expose the Engine API only over TLS with client certificates (`host`, `ca_material`, `cert_material`, `key_material` are read from `DOCKER_HOST`, `DOCKER_CERT_PATH` and `DOCKER_TLS_VERIFY` environment variables), never over plain TCP.
- **CI / GitHub Actions:** runners already provide a local Docker socket; there is no long-lived credential to store. Limit what pipelines can run by using isolated runners or a dedicated remote daemon with TLS client certificates stored as short-lived secrets.

Never mount the Docker socket into containers managed here and never enable privileged mode; a container with the socket is root on the host.

## Naming and labelling conventions

- Provider block lives at the root (`host = var.docker_host`); modules never configure a provider.
- Names derive from `name_prefix` and `environment`: network `<name_prefix>-<environment>-<suffix>`, container `<name_prefix>-<environment>-<suffix>`, image `<name_prefix>-<environment>-<suffix>:<tag>`.
- Every network and container gets the labels `project`, `environment`, `managed_by = "terraform"`. Pass `labels` to add or override keys. `docker image` has no labels; tag it with `project`, `environment` hints instead.
- Images are always referenced with an explicit tag, never `latest`. Container environment variables are for non-sensitive configuration only: everything in `env` is visible in state and `docker inspect`.

## Modules

| Module | Purpose | README |
|---|---|---|
| `network` | User-defined Docker network with driver, internal option and labels. | [modules/network](modules/network/README.md) |
| `container` | Image plus container with ports, env, networks, mounts, healthcheck, limits. | [modules/container](modules/container/README.md) |
| `image` | Local `docker_image` build from a Dockerfile. | [modules/image](modules/image/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `network` basic | Bridge network with standard labels. | [modules/network/examples/basic](modules/network/examples/basic/README.md) |
| `container` basic | Network plus nginx container with port and healthcheck. | [modules/container/examples/basic](modules/container/examples/basic/README.md) |
| `image` basic | Builds a local image from `app/Dockerfile`. | [modules/image/examples/basic](modules/image/examples/basic/README.md) |
| `web-stack` | Network plus nginx and redis containers. | [examples/web-stack](examples/web-stack/README.md) |

## Before you apply

- [ ] `docker info` succeeds against the daemon you intend to change (set `docker_host` in `terraform.tfvars` when it is not the default).
- [ ] The target ports are free (`docker ps` shows nothing bound to `web_port`).
- [ ] Docker daemon is recent enough for the images used (nginx 1.27, redis 7).
- [ ] No secrets in `env` or `build_args`; anything sensitive lives outside Terraform.
- [ ] Remote state is not shared between developers if they point at different Docker daemons; for teams keep per-daemon state files remote and locked, see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: containers are free but images stay on disk after destroy because of `keep_locally = true`.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. Local development can keep the default local state; see [terraform-core/backend.tf.example](../terraform-core/backend.tf.example) for other backends.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Cannot connect to the Docker daemon` | Daemon not running, or `docker_host` wrong for the platform. | Start Docker Desktop/daemon; on Windows use `npipe:////./pipe/docker_engine`. |
| `permission denied ... docker.sock` | User not in the `docker` group. | Add the user to the group, log out and back in (or use Docker Desktop). |
| `port is already allocated` | Another container or process holds `web_port`. | Change `web_port` in `terraform.tfvars` or stop the other process. |
| `Error: No such image` after a rebuild | Context files changed without tag change. | Bump `image_tag` or remove the old image with `docker image rm`; Docker caches layers. |
| `network ... has active endpoints` on destroy | Containers are still attached. | Destroy the containers in the same root before the network. |
| `pull access denied` | Mistyped image name or private registry without login. | Fix `image`, or `docker login` to the registry before applying. |
| Container restarts repeatedly | Command fails, or healthcheck never passes. | `docker logs <container>` and `docker inspect <container>`; adjust `env`, ports or healthcheck. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`), keeping `project`, `environment`, `name_prefix` and `labels`.
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [web-stack](examples/web-stack/README.md) does.
- For container orchestration beyond one host use [kubernetes](../kubernetes/README.md) or [helm](../helm/README.md); for cloud-managed containers use [aws](../aws/README.md), [azure](../azure/README.md) or [gcp](../gcp/README.md).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
