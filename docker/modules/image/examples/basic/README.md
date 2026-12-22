# docker/image - basic example

Builds local image `acme-demo-dev-app:v1` from `app/Dockerfile`, which copies a static `index.html` onto `nginx:1.27-alpine`.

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
docker image inspect "$(terraform output -raw image_name)" \
  --format '{{.RepoTags}} {{.Config.User}} {{.Architecture}}'
docker run --rm -d --name acme-demo-image-check -p 8081:80 "$(terraform output -raw image_name)"
curl -s http://127.0.0.1:8081/ | grep -o 'Built locally by Terraform'
docker rm -f acme-demo-image-check
```

Expected outputs:

- `image_id` - `sha256:` image ID
- `image_name` - `acme-demo-dev-app:v1`

The inspect command prints the repository tag, and `curl` finds the heading text inside the container.

## Destroy / cost

Building uses local disk only. `terraform destroy` forgets the image but keeps it on disk; remove it with `docker image rm acme-demo-dev-app:v1` if you no longer need it.

Back to the module: [../../README.md](../../README.md)
