#!/usr/bin/env bash
# Shell wrapper around the same checks as the Makefile.
# Usage: tools/apply-checks.sh [fmt|validate|lint|check|links|markdown|site|test]
#   fmt       terraform fmt -recursive
#   validate  terraform init -backend=false + terraform validate for every module and example
#   lint      tflint --recursive when tflint is installed (SKIPPED otherwise)
#   check     static validator + Markdown link checker + Markdown lint (no terraform binary needed)
#   links     Markdown link checker only
#   markdown  Markdown lint only
#   site      build the static documentation site into site/
#   test      static checks + terraform fmt/validate/test when the terraform binary exists
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TERRAFORM="${TERRAFORM:-terraform}"
NODE="${NODE:-}"

find_node() {
  if [ -n "$NODE" ]; then echo "$NODE"; return 0; fi
  if command -v node >/dev/null 2>&1; then echo node; return 0; fi
  if command -v nodejs >/dev/null 2>&1; then echo nodejs; return 0; fi
  return 1
}

need_node() {
  if ! find_node >/dev/null; then
    echo "ERROR: Node.js >= 20 is required for this target but was not found on PATH." >&2
    exit 1
  fi
}

have_terraform() {
  command -v "$TERRAFORM" >/dev/null 2>&1
}

roots() {
  find . -name versions.tf -not -path "./.terraform/*" -not -path "*/node_modules/*" -print0 \
    | sort -z \
    | while IFS= read -r -d '' f; do dirname "$f"; done
}

cmd_fmt() {
  if ! have_terraform; then echo "SKIPPED: terraform is not installed"; return 0; fi
  "$TERRAFORM" fmt -recursive
}

cmd_validate() {
  if ! have_terraform; then echo "SKIPPED: terraform is not installed"; return 0; fi
  local count=0 ok=0 failed=0
  while IFS= read -r d; do
    count=$((count + 1))
    echo "==> $d"
    if (cd "$d" && "$TERRAFORM" init -backend=false -input=false -no-color >/dev/null && "$TERRAFORM" validate -no-color); then
      ok=$((ok + 1))
    else
      failed=1
    fi
  done < <(roots)
  echo "validate: $ok/$count roots passed"
  return "$failed"
}

cmd_lint() {
  if command -v tflint >/dev/null 2>&1; then
    tflint --init && tflint --recursive
  else
    echo "SKIPPED: tflint is not installed"
  fi
}

cmd_check() {
  need_node
  local node_bin
  node_bin="$(find_node)"
  "$node_bin" tools/validate.mjs --static-only
  "$node_bin" tools/check-links.mjs
  "$node_bin" tools/lint-markdown.mjs
}

cmd_links() {
  need_node
  "$(find_node)" tools/check-links.mjs
}

cmd_markdown() {
  need_node
  "$(find_node)" tools/lint-markdown.mjs
}

cmd_site() {
  need_node
  "$(find_node)" tools/build-site.mjs
}

cmd_test() {
  need_node
  "$(find_node)" tools/validate.mjs
}

case "${1:-test}" in
  fmt) cmd_fmt ;;
  validate) cmd_validate ;;
  lint) cmd_lint ;;
  check) cmd_check ;;
  links) cmd_links ;;
  markdown) cmd_markdown ;;
  site) cmd_site ;;
  test) cmd_test ;;
  *)
    echo "Usage: $0 [fmt|validate|lint|check|links|markdown|site|test]" >&2
    exit 2
    ;;
esac
