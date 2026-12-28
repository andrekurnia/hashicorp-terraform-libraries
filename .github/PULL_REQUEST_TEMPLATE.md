## Summary

<!-- What changed and why. Link related issues, for example "Closes #12". -->

## Checklist

- [ ] All values are placeholders (`<ACCOUNT_ID>`, `example.com`, `changeme`) - no real secrets, account IDs or domains.
- [ ] No live cloud calls were made to author this change; no state, plans or credentials are included.
- [ ] `node tools/validate.mjs --static-only` passes.
- [ ] `node tools/check-links.mjs` passes.
- [ ] `node tools/lint-markdown.mjs` passes.
- [ ] `terraform fmt -check -recursive` passes (and `terraform validate` when a provider change was made).
- [ ] Module READMEs document every variable and output; new use cases follow the nine-section format and are indexed in `use-cases/README.md`.
- [ ] Counts in `README.md` and `use-cases/README.md` are updated when modules, examples or use cases were added.
- [ ] `CHANGELOG.md` has an entry under `Unreleased` for user-visible changes.
