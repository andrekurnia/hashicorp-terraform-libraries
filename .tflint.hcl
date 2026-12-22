# TFLint configuration for local `make lint` and the advisory CI job.
# The bundled "terraform" plugin needs no cloud credentials.

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
