# docker/image

Builds a tagged Docker image `<name_prefix>-<environment>-<image_suffix>:<image_tag>` from a local build context and Dockerfile.

## What it creates

| Resource | Purpose |
|---|---|
| `docker_image` | Local image built with `build { context, dockerfile, build_args }`, named `<name_prefix>-<environment>-<image_suffix>:<image_tag>` and kept on destroy (`keep_locally = true`). |

Minimum provider version: `kreuzwerker/docker ~> 3.0`. The build runs on the Docker daemon configured in the provider block. Changing `build_args` or the tag creates a new image; changing files in the build context does not trigger a rebuild until the image is removed locally, so remove the old image or bump `image_tag` to rebuild.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the image name. |
| `image_suffix` | `string` | `"app"` | Suffix appended to the repository name. |
| `image_tag` | `string` | `"local"` | Tag applied to the built image. |
| `build_context` | `string` | n/a | Path to the Docker build context directory. |
| `dockerfile` | `string` | `"Dockerfile"` | Dockerfile path relative to the build context. |
| `build_args` | `map(string)` | `{}` | Build arguments. Never use them for secrets. |

## Outputs

| Name | Description |
|---|---|
| `image_id` | ID of the built Docker image. |
| `image_name` | Repository and tag of the built image. |

## Usage

```hcl
module "image" {
  source = "./modules/image"

  project       = "acme"
  environment   = "dev"
  name_prefix   = "acme-shop"
  build_context = "${path.module}/app"
  image_tag     = "v1"
}
```

Pass `module.image.image_id` as the `image` of a `container` module to run the freshly built image. Never pass secrets through `build_args`: they persist in image history and metadata.

## Cost and cleanup

Builds use the local Docker daemon and disk. `terraform destroy` forgets the image but keeps it on disk because `keep_locally = true`; remove it with `docker image rm <repository>:<tag>`.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
