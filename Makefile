# Convenience targets for the terraform-libraries template pack.
# Run `make help` (or `tools/apply-checks.sh`) for the list of targets.

TERRAFORM ?= terraform
NODE ?= node
ROOTS := $(shell find . -name versions.tf -not -path "./.terraform/*" -not -path "*/node_modules/*" | sort | xargs -n1 dirname)

.PHONY: help fmt validate lint check links markdown site test

help:
	@echo "make fmt       - terraform fmt -recursive (rewrites files)"
	@echo "make validate  - terraform init -backend=false + validate for every module and example"
	@echo "make lint      - tflint --recursive when tflint is installed (SKIPPED otherwise)"
	@echo "make check     - static validator + Markdown link checker + Markdown lint (no terraform binary needed)"
	@echo "make links     - Markdown link checker only"
	@echo "make markdown  - Markdown lint only (tabs, trailing whitespace, blank lines, fence languages)"
	@echo "make site      - build the static documentation site into site/"
	@echo "make test      - validator with static checks + terraform fmt/validate/test when available"

fmt:
	$(TERRAFORM) fmt -recursive

validate:
	@set -e; for d in $(ROOTS); do \
		echo "==> $$d"; \
		(cd "$$d" && $(TERRAFORM) init -backend=false -input=false -no-color >/dev/null && $(TERRAFORM) validate -no-color) || exit 1; \
	done

lint:
	@if command -v tflint >/dev/null 2>&1; then \
		tflint --init && tflint --recursive; \
	else \
		echo "SKIPPED: tflint is not installed"; \
	fi

check:
	$(NODE) tools/validate.mjs --static-only
	$(NODE) tools/check-links.mjs
	$(NODE) tools/lint-markdown.mjs

links:
	$(NODE) tools/check-links.mjs

markdown:
	$(NODE) tools/lint-markdown.mjs

site:
	$(NODE) tools/build-site.mjs

test:
	$(NODE) tools/validate.mjs
