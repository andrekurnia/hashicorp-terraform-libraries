# docker/web-stack - web and cache stack example

Composes the `network` and `container` modules: bridge network `acme-demo-dev-app`, nginx `acme-demo-dev-web` published on host port 8080 and redis `acme-demo-dev-cache` limited to 128 MB, both on the same network so nginx can resolve `acme-demo-dev-cache` by name.

## What it creates

| Layer | Resources |
|---|---|
| Network | `docker_network` `acme-demo-dev-app` (bridge, labelled). |
| Web | `docker_image` `nginx:1.27-alpine` and `docker_container` `acme-demo-dev-web` with port `8080 -> 80` and a `wget` healthcheck. |
| Cache | `docker_image` `redis:7-alpine` and `docker_container` `acme-demo-dev-cache` with a `redis-cli ping` healthcheck and 128 MB memory limit. |

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set docker_host for your platform if needed (Windows: npipe:////./pipe/docker_engine)
# set web_port if 8080 is already in use
terraform init
terraform plan
terraform apply
```

## Verify

```bash
docker ps --filter "name=acme-demo-dev" --format '{{.Names}} {{.Status}} {{.Ports}}'
curl -s -o /dev/null -w '%{http_code}\n' "$(terraform output -raw web_url)"
docker exec "$(terraform output -raw web_container_name)" sh -c 'getent hosts acme-demo-dev-cache'
docker exec "$(terraform output -raw cache_container_name)" redis-cli ping
```

Expected outputs:

- `network_name` - `acme-demo-dev-app`
- `web_container_name` - `acme-demo-dev-web`
- `web_url` - `http://127.0.0.1:8080/`
- `cache_container_name` - `acme-demo-dev-cache`
- `cache_container_id` - 64-character container ID

Both containers report `healthy`, `curl` prints `200`, `getent hosts` resolves the cache container to its address on the shared network, and redis answers `PONG`.

## Destroy / cost

Free apart from the Docker host; both images stay on disk because `keep_locally = true`. `terraform destroy` removes the cache container, the web container and then the network.

See [M1.6](../../../use-cases/mid/M1.6-docker-web-cache-stack.md) for the guided walkthrough.
