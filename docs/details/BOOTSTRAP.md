# Bootstrap

Bootstrap configures the shell and supporting tools on a host. It can install
packages, initialize submodules, change configuration links and provision
language tools. Inspect the dry-run output before applying it.

## Start

From a checkout with GNU Make 4.4 or newer:

```bash
make help
DRY=1 make dot-bootstrap
```

When the plan is acceptable, run `make dot-bootstrap` deliberately. Set
`LANG_DEPS=1` to also install the configured Python and Node packages, or
`DEPS=1` to force Homebrew bundle reconciliation. The bootstrap stops on the
first failing pipeline step; inspect the error before retrying.

`make preflight`, `make init-submodules`, `make check <command>` and
`make config <command>` expose individual steps. Run `make help` for the
available dispatch commands and options. Individual steps may still change
your machine; use `DRY=1` to preview them.

## Script entry points

The [bootstrap script](../../scripts/dot-bootstrap.sh) supports direct
execution and sourcing, but they have different effects:

```bash
# Preview the full pipeline.
./scripts/dot-bootstrap.sh --dry-run

# Execute the full pipeline.
./scripts/dot-bootstrap.sh

# Define the bootstrap functions in the current shell; do not run the pipeline.
source ./scripts/dot-bootstrap.sh
```

When sourced, the script only defines and exports its functions. Calling
`source` alone is not an installation or a dry-run preview. The equivalent
preview after sourcing is `DOT_DRY_RUN=1 run`.

## Pipeline and controls

The `run` function checks Homebrew and its formula and cask bundles, configures
iCloud and submodules, then processes shell, SSH, Git, Python, Node, terminal,
oh-my-zsh, tmux and Vim configuration in order. Exact actions depend on host
state and tool availability. The script's dry-run-aware helpers print planned
mutations rather than executing them.

| Make parameter | Script environment                   | Purpose                                     |
| -------------- | ------------------------------------ | ------------------------------------------- |
| `DRY=1`        | `DOT_DRY_RUN=1`                      | Preview supported mutations                 |
| `DEPS=1`       | `DOT_DEPS=1`                         | Force Homebrew bundle reconciliation        |
| `LANG_DEPS=1`  | `DOT_INSTALL_LANG_DEPS=1`            | Install configured Python and Node packages |
| `DEBUG=1`      | —                                    | Enable Make recipe tracing                  |
| `VERBOSE=1`    | `DOT_VERBOSE=1` for vendor sub-makes | Request verbose vendor output               |

Submodule initialization in the bootstrap uses `git submodule update --init
--recursive`. For targeted status, initialization or updates, use
[`dot-submodule-sync.sh`](../../scripts/README.md#-dot-submodule-syncsh).
Its `update` command tracks upstream branches and is different from restoring
the revisions recorded by the parent checkout.

## Verify and troubleshoot

Run `make doctor` for a read-only host and vendor check, or
`./scripts/dot-deps-report.sh` for a dependency report. The
[dependency reference](DEPENDENCIES.md) describes the tools, and
[testing](../../test/README.md) distinguishes isolated tests from manual host
checks. The [Apple VM helper guide](../../bin/apple-vm-helper/README.md)
documents its separate build and current lifecycle limitations.
