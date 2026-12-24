# Documentation development

Use Python 3.12. Run `pdm install` and `pdm run docs-serve` from this repository. Edit Markdown in `docs/`. Keep the existing `mkdocs.yml` navigation and the project URL. Zensical reads the YAML directly. Use `pdm run docs-build` for a clean strict build into `site/` and `python scripts/check_docs.py site memo` to check local links and anchors.

Regenerate the API, tutorials, example excerpts and diagrams with `pdm run npm run docs:build`. Edit the model or generator when generated content needs correction. Commit the generated output. The review workflow checks the site without a deployment token. A merge into main updates the Pages artifact after approval. Keep the organization domain and repository path unchanged.

For rollback, revert the migration commit on a review branch, restore the previous lock with that commit and rerun the documentation workflow. If production serving is interrupted, redeploy the last successful Pages artifact while the revert is reviewed. No DNS change is needed.
