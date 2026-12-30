# Apple VM helper

The Swift `applevm-helper` executable is an experimental provider selected by
[`ivm.py`](../ivm.py) when available. It is not a complete native
Virtualization.framework implementation.

> **Warning:** In the current Swift source, only the `list` command initializes
> the VM manager. The lifecycle commands access that uninitialized manager in
> a fresh process and cannot be relied on. Do not use this helper as a
> production VM lifecycle controller.

## Build

The [Swift package](Package.swift) targets macOS 13 or later and Swift tools
5.9. With the required Apple toolchain installed:

```bash
swift build -c release --package-path bin/apple-vm-helper
```

The built executable is `bin/apple-vm-helper/.build/release/applevm-helper`.
The separately checked-in [`bin/applevm-helper`](../applevm-helper) may not
match a fresh build of the current source.

## Current source behavior

Successful commands emit JSON; errors are written to stderr. Missing required
arguments and unknown commands exit with status 2; operational errors use
status 1.

| Command                                      | Behavior in current source                                                                                                                                 |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `version`                                    | Returns the helper version.                                                                                                                                |
| `list [--root <dir>]`                        | Discovers recognizable VM bundle directories; the default root is `~/.vmctl/apple`.                                                                        |
| `start --bundle <path> --name <vm>`          | Lifecycle entry point is affected by the manager initialization issue above. Native launch is not implemented; the manager attempts a `vz` launch instead. |
| `stop --name <vm> [--grace <seconds>]`       | Affected by the initialization issue; the manager's stop implementation relies on a recorded live PID.                                                     |
| `status --name <vm>`                         | Affected by the initialization issue; the manager checks recorded runtime state and PID.                                                                   |
| `suspend --name <vm>` / `resume --name <vm>` | Affected by the initialization issue; even with an initialized manager, both operations report that they are not implemented.                              |

Bundle discovery accepts directories ending in `.bundle`, `.vm`, or `.vzvm`,
or containing a recognized marker such as `config.json` or `disk.img`.
Discovery can update or remove runtime state files when checking processes.
See [VMRuntime.swift](Sources/VMRuntime.swift) and
[VMFramework.swift](Sources/VMFramework.swift) for the exact behavior.

## Provider selection

`IVM_APPLE_PROVIDER=swift-native` selects the helper;
`IVM_APPLE_PROVIDER=vz` selects the separate `vz` CLI provider.
`IVM_APPLE_HELPER` overrides the helper path. The `vz` provider also does not
support suspend or resume. Provider selection and error handling are defined
in [`ivm.py`](../ivm.py).
