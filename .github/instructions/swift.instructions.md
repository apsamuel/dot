---
applyTo: "bin/apple-vm-helper/**/*.swift"
---

# Swift instructions

Follow [`AGENTS.md`](../../AGENTS.md). The Swift package in `bin/apple-vm-helper/` is an executable for Apple VM lifecycle commands and uses Foundation; `Package.swift` specifies Swift tools 5.9 and macOS 13.

- Preserve the helper's JSON stdout contract and stderr/error exit contract used by `bin/ivm.py`.
- Check the existing backend behavior before changing start, stop, suspend, resume, or status. Do not imply that a documented or TODO operation is implemented when the source says otherwise.
- No Swift test target is declared in `Package.swift`; validate source changes with the package build and report the absence of a test target accurately.

### Golden example: errors remain on stderr with an explicit exit status

Source: `bin/apple-vm-helper/Sources/main.swift`

```swift
func printError(_ message: String, exitCode: Int32 = 1) -> Never {
    fputs("[error] \(message)\n", stderr)
    exit(exitCode)
}
```

Definition of done: `swift build -c release --package-path bin/apple-vm-helper` succeeds and the command contract remains compatible with its Python caller.
