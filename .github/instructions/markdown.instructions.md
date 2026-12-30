---
applyTo: "README.md,CONTRIBUTING.md,docs/**/*.md,modules/**/*.md,bin/**/*.md,scripts/**/*.md,test/**/*.md,data/**/*.md,.github/copilot-instructions.md,.github/instructions/*.instructions.md"
---

# Markdown instructions

Follow [`AGENTS.md`](../../AGENTS.md). Keep repository documentation concise and linked to the closest executable source or owning reference. `make lint-md` checks all repository Markdown with Prettier; `make format-md` writes all matching Markdown files, including vendored Markdown.

- Preserve the documented distinction between isolated unit tests and manual host/toolchain smoke checks.
- Verify target names and script paths against the root `Makefile` and current `scripts/` files before documenting them; several older guides contain stale names.
- For behavior changes, update the relevant inventory or reference in `modules/README.md`, `bin/README.md`, `scripts/README.md`, or `docs/details/DOT_VARS.md`.
- Do not invent defaults. In particular, verify SBOM configuration in `data/sbom/package.json` and the extension source when the README disagrees.

### Golden example: link a command family to its implementation

Source: `modules/README.md`

```markdown
| `dot::output`             | Formatting, images, quotes, terminal dimensions       | [000-a-output.sh](000-a-output.sh)           |
```

Definition of done: `make lint-md` passes and any documented command or setting is backed by current source.
