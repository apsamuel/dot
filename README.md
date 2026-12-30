# dot

`dot` is a macOS-first ZSH configuration and bootstrap framework. It layers
shell modules and user tools over pinned Git submodules; it also includes a VM
control tool and a VS Code SBOM extension.

![Shell startup: zshrc loads the static layer, configuration and ordered dynamic modules; interactive-only work follows](docs/images/shell-startup.svg)

## Get started

The root [Makefile](Makefile) requires GNU Make 4.4 or newer. Review the
[bootstrap guide](docs/details/BOOTSTRAP.md) and its prerequisites before
changing your machine.

```bash
git clone --recurse-submodules https://github.com/apsamuel/dot.git ~/.dot
cd ~/.dot
make help
DRY=1 make dot-bootstrap
```

The last command previews the bootstrap. To apply it deliberately, run
`make dot-bootstrap`. For optional language package installation and
individual steps, see the [bootstrap guide](docs/details/BOOTSTRAP.md).

## Explore

| Component           | Purpose                                                         | Guide                                            |
| ------------------- | --------------------------------------------------------------- | ------------------------------------------------ |
| Shell modules       | Static foundation, ordered feature modules and command families | [Modules](modules/README.md)                     |
| Shell configuration | Runtime YAML, assets and automation profile                     | [Data](data/README.md)                           |
| User tools          | Git, secrets, macOS and VM utilities                            | [Bin](bin/README.md)                             |
| Apple VM helper     | Swift helper and its current implementation limits              | [Apple VM helper](bin/apple-vm-helper/README.md) |
| Maintenance         | Bootstrap, deployment, dependency and submodule scripts         | [Scripts](scripts/README.md)                     |
| SBOM extension      | Generate SBOMs with Syft and query OSV                          | [SBOM extension](data/sbom/README.md)            |
| Tests               | Isolated shell tests and separate manual smoke checks           | [Testing](test/README.md)                        |

In an initialized shell, use `dot::output help` or
`dot::static::shell help` to discover commands without running their
operational backends. See [command discovery](modules/README.md#command-discovery)
for the available families and compatibility boundaries.

## Documentation

The [documentation index](docs/README.md) links to the bootstrap, dependency,
configuration, secrets and vendoring references. For contribution conventions,
see [CONTRIBUTING.md](CONTRIBUTING.md). The [visual house style](docs/images/README.md)
describes the scalable diagrams used in these guides.
