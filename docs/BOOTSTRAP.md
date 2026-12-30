# Bootstrap and vendor management

For installation, dry runs, individual Make targets and submodule maintenance,
use the [bootstrap guide](details/BOOTSTRAP.md). It documents the current root
Makefile and bootstrap entry points.

Vendor commands are dispatched through `make vim`, `make omz` and `make tmux`;
run `make help` for the current subcommands. See the [vendored module
inventory](VENDORED_MODULES.md) and [maintenance scripts](../scripts/README.md)
for repository-specific references.
