# ⚫️ dot

![dot](./data/images/black-sun.jpg)

> _A shell deserves a better fate than dad jokes._

[![macOS](https://img.shields.io/badge/macOS-12%2B-black?logo=apple)](https://www.apple.com/macos/)
[![ZSH](https://img.shields.io/badge/zsh-5.8%2B-89e051?logo=gnu-bash&logoColor=white)](https://www.zsh.org)
[![Vendor-first](https://img.shields.io/badge/vendoring-submodules-orange?logo=git)](./vendor/README.md)
[![YAML config](https://img.shields.io/badge/config-YAML-cb171e?logo=yaml&logoColor=white)](./data/zsh.yaml)

---

## 🌑 About

**`dot`** is a ZSH configuration automation framework that turns your bare shell into a _productivity powerhouse_ in **seconds!**

It provides an idempotent, opinionated, modular, and extensible shell environment with sensible defaults, curated tooling, and a clean structure that scales from personal use to team adoption.

**`dot`** is **not** another shell framework — it is _configuration layered_ on top of proven open-source frameworks. It vendors them as git submodules, wires them together, adds quality-of-life helpers, and gets out of your way.

> See the [FAQ](./docs/FAQ.md) for the _why_.

---

## 🎯 Goals

- 🚀 **Zero friction onboarding** — a single `dot-bootstrap.sh` run sets up everything from scratch
- 🔋 **Batteries included** — the tools you actually reach for are already there
- 🧩 **Composable** — enable or disable individual modules with one env var
- ♻️ **Reproducible** — same setup on any supported machine, every time
- 🪞 **Transparent** — every module is plain shell you can read, fork, or delete
- 🔒 **Vendored** — every third-party dependency is a pinned submodule under [`vendor/`](./vendor/README.md)

---

## ✨ Features

| 🪶  | Feature               | Description                                                                                                                                        |
| --- | --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🔋  | Batteries Included    | `fzf`, `bat`, `thefuck`, `tmux`, `zsh-autosuggestions`, `navi`, `zsh_codex` wired up out of the box                                                |
| 🎨  | Sleek Prompt          | `powerlevel10k` with a pre-baked configuration — no wizard, no waiting                                                                             |
| 🧩  | Modular Library       | Two-tier`modules/` library: **static** helpers always loaded, plus 30+ **dynamic** snippets in lex order — disable any with a `DOT_DISABLE_*` flag |
| 🗂   | YAML-first Config     | [`data/zsh.yaml`](./data/zsh.yaml) is the single source of truth, parsed with `yq`                                                                 |
| 🔐  | Secrets Management    | Load**and mask** secrets from JSON without leaking them in history or output                                                                       |
| 🛠   | Language Environments | Python (`uv`), Node.js (`n`/`npm`), Rust (`rustup`), Java (`jenv`) all from one place                                                              |
| 🌱  | Vendor-first          | Submodules pin every upstream — no surprises when a project moves or breaks                                                                        |
| 🔄  | Submodule Sync        | [`scripts/submodule-sync.sh`](./scripts/dot-submodule-sync.sh) inits/updates root + nested submodules in parallel                                  |
| 🛡   | SBOM + OSV Scanner    | [`data/sbom/`](./data/sbom/) — VS Code extension that generates CycloneDX/SPDX SBOMs and scans them via OSV.dev                                    |
| 🤖  | Automation Profile    | [`data/configs/automation/.zshrc`](./data/configs/automation/.zshrc) — minimal headless ZSH for Copilot/CI (no p10k, no plugins, no banners)       |
| 🖥   | VM Control            | [`bin/ivm.py`](./bin/ivm.py) — unified VM lifecycle for UTM, QEMU, Podman, and Apple Virtualization.framework                                      |
| 🍎  | Apple VM Helper       | [`bin/applevm-helper`](./bin/apple-vm-helper/README.md) — native Swift binary using `Virtualization.framework`                                     |
| 🥷  | Dry-run Mode          | `DOT_DRY_RUN=1` (or `-n`) on bootstrap — preview every action before it touches your machine                                                       |

---

## Shell Command Help

In an initialized `dot` shell, discover commands without invoking their operational backends:

```bash
dot::output help
dot::output help pretty
dot::git diff --help
dot::static::ssh help create-key
dot::static::shell help
```

Existing direct functions remain available, such as `dot::output::pretty --help`. New family dispatchers default to help; `dot::static::shell` still defaults to version output. These are ordinary shell functions, with no new CLI runtime to install. See the [command-family inventory and compatibility boundaries](./modules/README.md#command-discovery) for available families and literal-data exceptions.

## 📋 Requirements

| Tool        | Version      | Purpose                                          |
| ----------- | ------------ | ------------------------------------------------ |
| 🍎 macOS    | 12 Monterey+ | Primary platform                                 |
| 🐚 ZSH      | 5.8+         | Required shell                                   |
| 🌳 Git      | 2.x+         | Submodule support                                |
| 🍺 Homebrew | latest       | Package manager (auto-installed)                 |
| 🔧`yq`      | 4.x          | YAML parsing for`data/zsh.yaml` (auto-installed) |
| 🦅`gh`      | 2.x          | GitHub CLI for plugin install (auto-installed)   |

> 🐧 Linux is _partially_ supported. ❌ Windows is **not** supported.

---

## 🚀 Installation

Full end-to-end setup, from a bare machine to a working `dot` shell:

### Quick Start (Makefile)

```bash
# 1. Clone to ~/.dot — pull every vendored submodule (root + nested) in one shot
git clone --recurse-submodules https://github.com/apsamuel/dot.git ~/.dot
cd ~/.dot

# 2. (Already cloned without --recurse-submodules?) Initialise + fetch them now
make install-submodules

# 3. (Optional) Preview every install action without changing your system
DRY=1 make install

# 4. Run install for real — installs deps, symlinks ~/.zshrc + ~/.p10k.zsh,
#    wires up vendored oh-my-zsh / oh-my-tmux, builds applevm-helper
make install

# 5. (First time only) Pull language deps declared in data/zsh.yaml
LANG_DEPS=1 make install

# 6. Make ZSH your default shell if it isn't
chsh -s "$(which zsh)"

# 7. First run — reload your shell. Static modules load first, then the
#    numbered dynamic modules in lex order.
exec zsh
```

> 🔁 Re-running `make install` is always safe — install is idempotent.

### Install Parameters

| Flag          | Effect                                                       |
| ------------- | ------------------------------------------------------------ |
| `DRY=1`       | Preview all actions without changing your system             |
| `DEBUG=1`     | Enable bash xtrace for detailed debugging                    |
| `DEPS=1`      | Force reinstall Homebrew bundle                              |
| `LANG_DEPS=1` | Install language deps (Python/Node/Rust) from`data/zsh.yaml` |

### Individual Install Steps

Run specific install steps instead of the full pipeline:

```bash
make install-info         # Preflight checks
make install-brew         # Ensure Homebrew
make install-deps         # CLI dependencies
make install-submodules   # Git submodules
make install-zsh          # Configure ZSH
make install-langs        # Python + Node
make install-vim          # Vim/Neovim config
make install-tmux         # Tmux config
```

### Vendor Management

Each vendor under `vendor/` has its own Makefile with a consistent interface.
The root Makefile provides passthrough targets that propagate `DRY`, `DEBUG`,
and `VERBOSE` flags automatically:

```bash
# Vim/Neovim plugins
make vim-list                         # list vendored plugins
make vim-add PLUGIN=owner/repo BUNDLE=shared  # vendor a new plugin
make vim-rm  PLUGIN=name BUNDLE=shared        # remove a plugin

# oh-my-zsh custom plugins/themes
make omz-add-plugin OWNER=org REPO=name       # add a custom plugin
make omz-sync-plugins                         # reconcile from data/zsh.yaml
make omz-doctor                               # read-only health check

# tmux plugins
make tmux-install                     # link configs + sync plugins
make tmux-add-plugin PLUGIN=owner/repo
make tmux-status                      # check config health

# Dry-run works end-to-end through all vendors
DRY=1 make vim-add PLUGIN=owner/repo BUNDLE=shared
```

You can also `cd` into any vendor directory and invoke `make help` directly.
See [`vendor/README.md`](./vendor/README.md) for the full interface reference.

### Manual Alternative (Scripts)

If you prefer direct script invocation without Make:

```bash
# Preview install
DOT_DRY_RUN=1 source ./scripts/dot-bootstrap.sh

# Run install
source ./scripts/dot-bootstrap.sh

# Install language deps
DOT_INSTALL_LANG_DEPS=1 source ./scripts/dot-bootstrap.sh
```

See [BOOTSTRAP.md](./docs/details/BOOTSTRAP.md) for a step-by-step walkthrough and [scripts/README.md](./scripts/README.md) for submodule management details.

---

## 🗺️ Directory Structure

`dot` organises shell behaviour into two complementary tiers — **static modules** and **dynamic modules** — backed by vendored upstreams and maintainer scripts.

```sh
.dot/
├── zshrc                  # 🐚 Main ZSH entry point — symlinked to ~/.zshrc
├── modules/               # 🧩 The dot module library (formerly “zlib”)
│   ├── static/            # 🪨 STATIC modules — functions/vars always loaded,
│   │                      #    sourced first so later modules + bin/ tools can rely on them
│   └── NNN-x-name.sh      # 🌀 DYNAMIC modules — loaded in lex order; each is a
│                          #    self-contained snippet of targeted functionality
├── bin/                   # 🛠  User-facing tooling prepended to $PATH at shell startup
│   │                      #    (ivm, ictl, secret-*, git-*, applevm-helper, …)
│   └── apple-vm-helper/   #    Swift sources for the native Apple VM helper binary
├── vendor/                # 🌱 Vendored git submodules — keep dot self-contained
│                          #    (oh-my-zsh, oh-my-tmux, fzf-git, bash-commons, figlet-fonts,
│                          #     plus nested oh-my-zsh custom plugins/themes)
├── scripts/               # 🔧 Internal dot maintenance tooling (bootstrap, deploy, sync, audits)
│                          #    prepended to $PATH for easy invocation after shell startup
├── config/                # ⚙️  Runtime configuration
│   ├── shell/             #    p10k preset
│   ├── langs/             #    Python requirements seed
│   └── automation/        # 🤖 Minimal headless ZSH profile for Copilot / CI
├── data/                  # 📦 Data assets
│   ├── zsh.yaml           # 🗂  Source of truth (plugins, theme, options, language deps)
│   ├── Brewfile           # 🍺 Homebrew bundle
│   ├── quotes.yaml        # 💭 Splash quotes
│   ├── images/            # 🖼  Branding (black-sun)
│   ├── configs/           #    Terminal + shell config snapshots
│   └── sbom/              # 🛡  VS Code SBOM + OSV scanner extension
├── test/                  # 🧪 Smoke tests for toolchains and shell behaviour
└── docs/                  # 📚 Documentation tree
```

### 🪨 Static vs 🌀 Dynamic Modules

| Tier          | Path                 | Loaded                                                                 | Purpose                                                                                                                                                            |
| ------------- | -------------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 🪨**Static**  | `modules/static/`    | First — sourced explicitly by`zshrc`                                   | Foundational env (`DOT_*` vars, autoloads, limits, ssh helpers, `dot::static::shell`). Always available; consumed by every dynamic module and by internal tooling. |
| 🌀**Dynamic** | `modules/NNN-x-*.sh` | Lex order via`dot::static::foundation::load-modules` after the statics | Targeted, individually disable-able snippets (homebrew, git, mac, podman, p10k, tmux, node, python, rust, java, sre, …).                                           |

Both tiers are plain `.sh` files. See [modules/README.md](./modules/README.md) for the full inventory and the `DOT_DISABLE_*` flags that toggle each dynamic module off.

### 🧭 Startup Load Order

`zshrc` loads in this order:

1. `modules/static/dotenv.sh`
2. `scripts/dot-bootstrap.sh` (if present)
3. `modules/static/foundation.sh`
4. `modules/static/ssh.sh`
5. `modules/static/limits.sh`
6. `modules/static/autoload.sh`
7. `modules/static/dot.sh`
8. `dot::static::foundation::load-zsh-options` from `data/zsh.yaml`
9. `dot::static::foundation::load-modules` (every `modules/NNN-*-*.sh` in lexical order)

### 🛣 PATH Contributions

At startup, `modules/000-a-paths.sh` prepends these directories (when present):

1. `$HOME/Tools/edirect`
2. `$DOT_DIRECTORY/bin`
3. `$DOT_DIRECTORY/scripts`
4. `$HOME/bin` (created automatically if missing)

This means user-facing commands in `bin/` and internal-maintainer commands in `scripts/` are directly callable in interactive shells.

> **Deprecation notice — 🐢 Turtle has moved.** The `turtle/` shell/language project has been
> extracted from `dot` into its own repository at [https://github.com/apsamuel/turtle](https://github.com/apsamuel/turtle). Update any
> scripts, aliases, or `rust-analyzer` config that pointed at `~/.dot/turtle` — that path no longer exists here.

---

## 🧰 `dot::static::shell` Command

`dot::static::shell` is the framework's built-in CLI. It's defined in the static module [`modules/static/dot.sh`](./modules/static/dot.sh), so it's available in **every** shell that loads `dot` — no opt-out, no plugin to enable.

```text
dot::static::shell <command> [options]
```

| Command              | Purpose                                                                                                                     |
| -------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `version`            | Print current branch, short revision, last-commit date, and author (default action).                                        |
| `help`               | Show inline usage for every command (also`-h` / `--help`).                                                                  |
| `update`             | `git pull` the `dot` repo, then `omz update`.                                                                               |
| `reload [-d]`        | Re-source the shell via`omz reload`. `-d`/`--debug` enables `set -x` tracing.                                               |
| `refresh-modules`    | Re-run`dot::static::foundation::load-modules` to re-source every dynamic module in the current shell.                       |
| `load-options`       | Re-apply the curated zsh options (`dot::static::foundation::load-zsh-options`).                                             |
| `printenv`           | Dump every`DOT_*` variable, masking anything that looks like a secret.                                                      |
| `changelog [-a\|-d]` | Pretty-printed git log (last 7 commits by default;`-a` for all, `-d` for diffs).                                            |
| `secrets <action>`   | Manage`~/Library/Mobile Documents/.../dot/secrets.json` — see below.                                                        |
| `add-plugin <url>`   | Add an OMZ plugin as a submodule under`vendor/oh-my-zsh/custom/plugins/`.                                                   |
| `add-theme  <url>`   | Add an OMZ theme as a submodule under`vendor/oh-my-zsh/custom/themes/`.                                                     |
| `vendor <action>`    | Forward to[`scripts/submodule-sync.sh`](./scripts/dot-submodule-sync.sh) — manage every vendored submodule (root + nested). |

### 🔐 `dot::static::shell secrets`

Read/write/import secrets stored as JSON in iCloud (`$ICLOUD/dot/secrets.json`).

```text
dot::static::shell secrets <action> [--key <name>] [--value <val>]
```

| Action      | Effect                                                                     |
| ----------- | -------------------------------------------------------------------------- |
| `--list`    | List every secret key.                                                     |
| `--all`     | Print`key=********` for every secret (masked).                             |
| `--details` | Print`key=value` for every secret (**unmasked** — use with care).          |
| `--get`     | Print one secret value. Requires`--key`.                                   |
| `--set`     | Upsert a secret. Requires`--key` and `--value`.                            |
| `--add`     | Add a new secret; fails if the key already exists.                         |
| `--update`  | Update an existing secret; fails if the key does not exist.                |
| `--remove`  | Delete a secret. Requires`--key`.                                          |
| `--import`  | Load secrets into the live shell environment (populates`DOT_SECRET_KEYS`). |
| `--export`  | Dump the raw`secrets.json` to stdout.                                      |

### 📦 `dot::static::shell vendor`

Thin pass-through to the submodule manager. Same flags as `scripts/submodule-sync.sh`:

```bash
dot::static::shell vendor status              # show every submodule + nested submodule
dot::static::shell vendor init    -j 8        # parallel first-time fetch
dot::static::shell vendor update  -n -v       # dry-run, verbose
dot::static::shell vendor list                # list configured submodules
```

---

## 🎚️ Customization

`dot` is controlled through environment variables. Set any of these before sourcing `~/.zshrc` to change behaviour:

| 🔧 Variable              | Default | Effect                                                            |
| ------------------------ | ------- | ----------------------------------------------------------------- |
| `DOT_DEBUG`              | `0`     | Print each module as it loads                                     |
| `DOT_DRY_RUN`            | `0`     | Bootstrap prints actions without executing them                   |
| `DOT_DEPS`               | `0`     | Force re-installation of bootstrap dependencies (brew, gh, yq, …) |
| `DOT_INSTALL_LANG_DEPS`  | `0`     | Install language deps (pip, npm, cargo) listed in`data/zsh.yaml`  |
| `DOT_NVM_INSTALL_LTS`    | `0`     | Install Node.js LTS during bootstrap                              |
| `DOT_DISABLE_BREW`       | `0`     | Skip Homebrew setup                                               |
| `DOT_DISABLE_EXTENSIONS` | `0`     | Skip iTerm2 / thefuck / autosuggestions / syntax highlighting     |
| `DOT_DISABLE_GIT`        | `0`     | Skip git module                                                   |
| `DOT_DISABLE_NODE`       | `0`     | Skip Node.js environment setup                                    |
| `DOT_DISABLE_RUST`       | `0`     | Skip Rust environment setup (rustup PATH, `dot::rust` helpers)    |
| `DOT_DISABLE_MAC`        | `0`     | Skip macOS-specific helpers                                       |
| `DOT_DISABLE_OUTPUTS`    | `0`     | Skip splash, quotes, ascii art                                    |
| `DOT_DISABLE_P10K`       | `0`     | Skip Powerlevel10k prompt                                         |

> Full reference: [`docs/details/DOT_VARS.md`](./docs/details/DOT_VARS.md)

---

## 🌱 Open Source — Vendored as Submodules

See the [generated recursive inventory](./docs/VENDORED_MODULES.md) for all vendored modules, source URLs, checked-out versions, and pinned commits. Regenerate with `bash scripts/dot-vendor-inventory.sh`.

Every third-party dependency below is pinned as a git submodule under [`vendor/`](./vendor/README.md). This guarantees reproducible installs even when upstream repos move, rename, or break.

| 🧩 Project                                                                | Purpose                                                                     | Location                                                |
| ------------------------------------------------------------------------- | --------------------------------------------------------------------------- | ------------------------------------------------------- |
| 🐚[oh-my-zsh](https://ohmyz.sh)                                           | ZSH plugin & theme framework                                                | `vendor/oh-my-zsh/`                                     |
| 🪟[oh-my-tmux](https://github.com/gpakosz/.tmux)                          | Tmux config framework (plugins as submodules at`$TMUX_PLUGIN_MANAGER_PATH`) | `vendor/oh-my-tmux/`                                    |
| 🔍[fzf-git](https://github.com/junegunn/fzf-git.sh)                       | fzf bindings for git ops                                                    | `vendor/fzf-git/`                                       |
| 🛠[bash-commons](https://github.com/gruntwork-io/bash-commons)             | Reusable bash helpers                                                       | `vendor/bash-commons/`                                  |
| 🔠[figlet-fonts](https://github.com/xero/figlet-fonts)                    | Figlet fonts for`toFiglet`                                                  | `vendor/figlet-fonts/`                                  |
| ⚡[powerlevel10k](https://github.com/romkatv/powerlevel10k)               | ZSH prompt theme                                                            | `vendor/oh-my-zsh/custom/themes/powerlevel10k/`         |
| 💡[zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Fish-style suggestions                                                      | `vendor/oh-my-zsh/custom/plugins/zsh-autosuggestions/`  |
| ⌨️[fzf-tab](https://github.com/Aloxaf/fzf-tab)                            | Replace ZSH completion menu with fzf                                        | `vendor/oh-my-zsh/custom/plugins/fzf-tab/`              |
| ✏️[zsh-vi-mode](https://github.com/jeffreytse/zsh-vi-mode)                | Enhanced vi mode                                                            | `vendor/oh-my-zsh/custom/plugins/zsh-vi-mode/`          |
| 🌈[F-Sy-H](https://github.com/z-shell/F-Sy-H)                             | Feature-rich syntax highlighting                                            | `vendor/oh-my-zsh/custom/plugins/F-Sy-H/`               |
| 🤖[zsh_codex](https://github.com/tom-doerr/zsh_codex)                     | LLM-powered shell completion                                                | `vendor/oh-my-zsh/custom/plugins/zsh_codex/`            |
| 🧭[navi](https://github.com/denisidoro/navi)                              | Interactive cheatsheet                                                      | `vendor/oh-my-zsh/custom/plugins/navi/`                 |
| 🐍 [conda-zsh-completion](https://github.com/esc/conda-zsh-completion)    | Conda completion                                                            | `vendor/oh-my-zsh/custom/plugins/conda-zsh-completion/` |

Each plugin entry in [`data/zsh.yaml`](./data/zsh.yaml) carries an `enabled` flag that controls **selective initialisation** at shell start, _without_ deinit'ing the submodule on disk.

> Initialise / update them all in parallel:
>
> ```bash
> ./scripts/submodule-sync.sh init     # first-time fetch
> ./scripts/submodule-sync.sh update   # pull latest tracked branches
> ./scripts/submodule-sync.sh status   # show clean/dirty/missing
> ```

Also reached via Homebrew: 🍺 [`fzf`](https://github.com/junegunn/fzf), 🐈 [`bat`](https://github.com/sharkdp/bat), 💢 [`thefuck`](https://github.com/nvbn/thefuck).

---

## 🤝 Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines on adding modules, reporting issues, and submitting pull requests.

---

## 📚 Further Reading

| 📄 Document                                | Description                                   |
| ------------------------------------------ | --------------------------------------------- |
| [FAQ](./docs/FAQ.md)                       | Common questions answered                     |
| [BOOTSTRAP](./docs/details/BOOTSTRAP.md)   | Full bootstrap walkthrough                    |
| [FRAMEWORKS](./docs/details/FRAMEWORKS.md) | Frameworks used and why                       |
| [SECRETS](./docs/details/SECRETS.md)       | Loading & masking secrets                     |
| [DOT_VARS](./docs/details/DOT_VARS.md)     | Every`DOT_*` env var, audited                 |
| [modules/README](./modules/README.md)      | ZSH modules reference                         |
| [bin/README](./bin/README.md)              | Scripts available on`$PATH`                   |
| [vendor/README](./vendor/README.md)        | Vendored submodules                           |
| [scripts/README](./scripts/README.md)      | Submodule sync & repo automation              |
| [data/README](./data/README.md)            | Data assets, config, Brewfile, SBOM extension |
