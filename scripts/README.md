# 📜 scripts/

Repository maintenance scripts. Unlike [`bin/`](../bin/README.md) (general user-facing tooling), `scripts/` contains **internal dot utilities** for bootstrap, deploy, sync, and audits. `modules/000-a-paths.sh` prepends this directory to `$PATH`, so these commands are callable directly in a loaded `dot` shell.

---

## 🚀 [`dot-bootstrap.sh`](dot-bootstrap.sh)

First-run installer — configures dependencies, links, submodules and tools. Direct execution runs the pipeline; sourcing only defines functions. Full reference: [BOOTSTRAP.md](../docs/details/BOOTSTRAP.md).

```bash
./scripts/dot-bootstrap.sh --dry-run
./scripts/dot-bootstrap.sh
DOT_INSTALL_LANG_DEPS=1 ./scripts/dot-bootstrap.sh
```

---

## 🌥 [`dot-deploy-config.sh`](dot-deploy-config.sh) & [`dot-deploy-rc.sh`](dot-deploy-rc.sh)

Mirror the repo's runtime config and shell rc to the iCloud Drive copy used as the cross-machine source of truth.

| Script                                           | Effect                                              |
| ------------------------------------------------ | --------------------------------------------------- |
| [`dot-deploy-config.sh`](./dot-deploy-config.sh) | `cp data/zsh.yaml → $ICLOUD/dot/shell/zsh/zsh.yaml` |
| [`dot-deploy-rc.sh`](./dot-deploy-rc.sh)         | `cp zshrc → $ICLOUD/dot/shell/zsh/rc`               |

Both require `$ICLOUD` to be exported (the bootstrap step links `~/Library/Mobile Documents/com~apple~CloudDocs` → `~/iCloud`).

---

## 🌱 [`dot-submodule-sync.sh`](dot-submodule-sync.sh)

Manage every submodule in the repo — both **root-level** (`vendor/oh-my-zsh`, `vendor/oh-my-tmux`, `vendor/fzf-git`, `vendor/bash-commons`, `vendor/figlet-fonts`) and **nested** (powerlevel10k, fzf-tab, F-Sy-H, navi, zsh-autosuggestions, zsh-vi-mode, zsh_codex, conda-zsh-completion under `vendor/oh-my-zsh/custom/`).

### 🧭 Subcommands

| Command  | Effect                                                               |
| -------- | -------------------------------------------------------------------- |
| `status` | Report checkout state for every submodule (root + nested)            |
| `init`   | Initialise + recursively fetch all submodules (first-time bootstrap) |
| `update` | Pull latest tracked branch for every submodule                       |
| `list`   | Print all registered paths and remote URLs                           |

### 🎚️ Flags

| Flag   | Effect                                                 |
| ------ | ------------------------------------------------------ |
| `-n`   | Dry-run — print commands instead of executing          |
| `-v`   | Verbose — pass `--verbose` to `git submodule`          |
| `-j N` | Parallel jobs for `git submodule update` (default `4`) |
| `-h`   | Help                                                   |

### 🧪 Examples

```bash
./scripts/dot-submodule-sync.sh status                   # full report
./scripts/dot-submodule-sync.sh -j 8 init                # parallel first-time fetch
./scripts/dot-submodule-sync.sh update                   # pull latest everywhere
./scripts/dot-submodule-sync.sh update vendor/oh-my-zsh  # target a single path
./scripts/dot-submodule-sync.sh -n update                # preview only
./scripts/dot-submodule-sync.sh list                     # paths + URLs
```

### 🔑 SSH → HTTPS Rewriting

During `init`, if `ssh-agent` has no loaded identities, nested GitHub SSH
URLs are rewritten to HTTPS in the parent submodule's Git configuration.
The original `.gitmodules` entries are not changed. This does not cover root
submodules or the `update` command.

### 🪆 Two-Step Nested Handling

`init` runs in two passes:

1. **Root submodules** — `git submodule update --init` against `.gitmodules` at the repo root.
2. **Nested submodules** — for each submodule that itself has `.gitmodules` (notably `vendor/oh-my-zsh`), recurse into it and initialise its children.

This avoids the silent partial-checkout problem of `git submodule update --init --recursive` when nested URLs need rewriting.

---

## Vendored module inventory

Run [`dot-vendor-inventory.sh`](dot-vendor-inventory.sh) to regenerate the [recursive vendored module inventory](../docs/VENDORED_MODULES.md):

```bash
bash scripts/dot-vendor-inventory.sh
```

The generator works from any directory, using its own repository location. It runs offline and changes only the generated Markdown, not submodule checkouts or pins. The inventory includes source URLs, configured upstream remotes, linked checkout and parent-pin SHAs, version descriptions, and checkout state at every initialized depth. Regenerate after updating submodules; missing checkouts are explicitly marked and their descendants cannot be enumerated until initialized.

---

## 🩺 [`dot-deps-report.sh`](dot-deps-report.sh)

Audit the host for the system dependencies catalogued in [`docs/details/DEPENDENCIES.md`](../docs/details/DEPENDENCIES.md). The script carries its own tier table — every entry is checked with `command -v` and reported as `🟢 ok`, `🟠 missing (optional)`, or `🔴 missing (REQUIRED)`.

### 🎚️ Flags

| Flag           | Effect                                               |
| -------------- | ---------------------------------------------------- |
| `--tier <N>`   | Restrict the audit to a single tier (`0`–`4`)        |
| `-q`/`--quiet` | Print only the missing items                         |
| `--json`       | Emit machine-readable JSON (`results[]` + `summary`) |
| `--list`       | Dump the in-script tier table verbatim and exit      |
| `-h`/`--help`  | Help                                                 |

### 🚦 Exit codes

| Code | Meaning                                                        |
| ---- | -------------------------------------------------------------- |
| `0`  | All Tier 0 required tools present (optional gaps allowed)      |
| `1`  | At least one Tier 0 required tool is missing — safe to gate CI |
| `2`  | Bad usage                                                      |

### 🧪 Examples

```bash
./scripts/dot-deps-report.sh                 # full audit, human-readable
./scripts/dot-deps-report.sh --tier 0        # essentials only
./scripts/dot-deps-report.sh -q              # show only what's missing
./scripts/dot-deps-report.sh --json | jq     # machine-readable summary
./scripts/dot-deps-report.sh --list          # dump tier table
```

---

## 🔗 Related

| Doc                                                               | Purpose                                        |
| ----------------------------------------------------------------- | ---------------------------------------------- |
| [`vendor/README.md`](../vendor/README.md)                         | Inventory of vendored libraries                |
| [`docs/details/FRAMEWORKS.md`](../docs/details/FRAMEWORKS.md)     | Why each framework is vendored                 |
| [`docs/details/BOOTSTRAP.md`](../docs/details/BOOTSTRAP.md)       | First-run flow and submodule initialization    |
| [`docs/details/DEPENDENCIES.md`](../docs/details/DEPENDENCIES.md) | Engineer reference for every system dependency |
