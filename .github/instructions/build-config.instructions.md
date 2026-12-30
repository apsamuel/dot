---
applyTo: "Makefile,.dependencies.yml,data/**/*.yaml,data/**/*.yml,.github/workflows/*.yaml,.github/workflows/*.yml"
---

# Build and configuration instructions

Follow [`AGENTS.md`](../../AGENTS.md). The root Makefile is the executable source for available targets and requires GNU Make 4.4+. `data/zsh.yaml` is runtime shell configuration; `.dependencies.yml` is the source for generated Homebrew bundles; `.github/workflows/` contains the real CI gates.

- Preserve Make's Bash strict-mode recipe behavior and vendor flag propagation.
- Do not edit generated `data/Brewfile` or `data/Brewfile.cask` directly; update `.dependencies.yml`, run `make brewfile`, and verify with `make brewfile-check`.
- Keep shell config keys grounded in `data/zsh.yaml` and the code that reads them. Prefer executable code over stale docs where names or values conflict.
- Do not alter CI triggers or failure thresholds to make a change pass. The current workflows are CodeQL and TruffleHog; no local target reproduces either workflow.
- Treat bootstrap and vendor targets as potentially mutating. Use dry-run variants for preview and do not run a real install without explicit user intent.

### Golden example: propagate root dry-run and debug flags to vendor Makefiles

Source: `Makefile`

```makefile
VENDOR_FLAGS := DRY="$(DRY)" DEBUG="$(DEBUG)" VERBOSE="$(VERBOSE)" DOT_DRY_RUN="$(DRY)" DOT_DEBUG="$(DEBUG)" DOT_VERBOSE="$(VERBOSE)"
```

Definition of done: `make brewfile-check` passes for dependency bundle changes, and relevant dry-run or CI behavior is checked without weakening existing gates.
