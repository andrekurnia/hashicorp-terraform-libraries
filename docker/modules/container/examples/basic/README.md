# docker/container - basic example

Creates network `acme-demo-dev-app` and runs `nginx:1.27-alpine` as container `acme-demo-dev-app` on that network, publishing container port 80 on host port 8080 with a `wget` healthcheck.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# set docker_host for your platform if needed (Windows: npipe:////./pipe/docker_engine)
terraform init
terraform plan
terraform apply
```

## Verify

```bash
docker ps --filter "name=$(terraform output -raw container_name)" --format '{{.Names}} {{.Status}} {{.Ports}}'
docker inspect "$(terraform output -raw container_name)" --format '{{.State.Health.Status}} {{range .NetworkSettings.Networks}}{{.NetworkID}} {{end}}'
curl -s -o /dev/null -w '%{http_code}\n' "http://127.0.0.1:8080/"
```

Expected outputs:

- `network_name` - `acme-demo-dev-app`
- `container_id` - 64-character container ID
- `container_name` - `acme-demo-dev-app`
- `image_id` - ID of `nginx:1.27-alpine`

`docker ps` shows the container Up with `0.0.0.0:8080->80/tcp`, the health status becomes `healthy` within about 30 seconds, and `curl` prints `200`.

## Destroy / cost

Free apart from the Docker host. `terraform destroy` removes the container and then the network, but keeps the pulled image because `keep_locally = true`.

Back to the module: [../../README.md](../../README.md)
