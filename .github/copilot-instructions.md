# Copilot instructions

`dot` is a macOS-first ZSH configuration and bootstrap framework, with shell modules, user tools, an Apple VM helper, and a VS Code SBOM extension.

Read and follow [`AGENTS.md`](../AGENTS.md) at the repository root before any task. It is the authoritative project map; where this file and `AGENTS.md` could differ, `AGENTS.md` wins.

Language- and stack-specific rules live in `.github/instructions/*.instructions.md` and apply by `applyTo` glob.

Validate work with: `make test`, `make lint-md`, `make brewfile-check`, `make dry-run-verify`, `swift build -c release --package-path bin/apple-vm-helper`, `cd data/sbom && npm run compile`, and `cd data/sbom && npm run lint`.
