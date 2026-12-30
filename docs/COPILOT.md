# AI instruction files

This repository keeps one authoritative project guide and thin harness-specific pointers.

| File | Purpose | Read by |
| --- | --- | --- |
| [`AGENTS.md`](../AGENTS.md) | Authoritative project map, commands, conventions, examples, and MCP guidance. | GitHub Copilot cloud agent, code review, VS Code Chat, Copilot CLI; Claude Code through `CLAUDE.md`; Antigravity; other `AGENTS.md`-aware agents. |
| [`CLAUDE.md`](../CLAUDE.md) | One-line import of `AGENTS.md`. | Claude Code. |
| [`.github/copilot-instructions.md`](../.github/copilot-instructions.md) | Repository-wide Copilot pointer and validation commands. | GitHub Copilot surfaces, including GitHub.com Chat, VS Code, Visual Studio, JetBrains, CLI, cloud agent, and code review. |
| [`.github/instructions/shell.instructions.md`](../.github/instructions/shell.instructions.md) | Bash/ZSH modules, scripts, entry point, and shell tests. | Copilot path-scoped instructions and code review when `applyTo` matches. |
| [`.github/instructions/python.instructions.md`](../.github/instructions/python.instructions.md) | Standalone Python utilities in `bin/`. | Copilot path-scoped instructions and code review when `applyTo` matches. |
| [`.github/instructions/swift.instructions.md`](../.github/instructions/swift.instructions.md) | Apple VM helper Swift package. | Copilot path-scoped instructions and code review when `applyTo` matches. |
| [`.github/instructions/typescript.instructions.md`](../.github/instructions/typescript.instructions.md) | TypeScript VS Code SBOM extension. | Copilot path-scoped instructions and code review when `applyTo` matches. |
| [`.github/instructions/build-config.instructions.md`](../.github/instructions/build-config.instructions.md) | Root Makefile, runtime YAML, dependency manifest, and CI workflow files. | Copilot path-scoped instructions and code review when `applyTo` matches. |
| [`.github/instructions/markdown.instructions.md`](../.github/instructions/markdown.instructions.md) | Repository documentation and instruction Markdown. | Copilot path-scoped instructions and code review when `applyTo` matches. |

## Harness references

| Harness | Reads from this suite | Official documentation |
| --- | --- | --- |
| GitHub Copilot in VS Code | `.github/copilot-instructions.md` and `AGENTS.md`, plus `.github/instructions/*.instructions.md` by `applyTo` glob. The selected agent harness decides which project file loads; the Claude harness reads `CLAUDE.md`. | [Use custom instructions in VS Code](https://code.visualstudio.com/docs/agent-customization/custom-instructions) · [Custom instructions reference](https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference) |
| GitHub Copilot CLI | `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, and `.github/instructions/**/*.instructions.md`, discovered from the repository root down to the working file. `/instructions` lists what a session loaded. | [Adding custom instructions for GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions) |
| GitHub Copilot in JetBrains IDEs (IntelliJ IDEA and the other JetBrains IDEs, via the Copilot plugin) | A single `.github/copilot-instructions.md`; the plugin documents no `AGENTS.md` or path-scoped instruction support, which is why the pointer file carries the build/test/format commands verbatim. | [Adding repository custom instructions in your IDE (JetBrains)](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/customize-copilot/configure-custom-instructions/add-repository-instructions-in-your-ide?tool=jetbrains) |
| Claude Code | `CLAUDE.md` (the one-line `@AGENTS.md` import). Current releases can also load `AGENTS.md` directly when no `CLAUDE.md` is present. | [How Claude remembers your project](https://code.claude.com/docs/en/memory) |
| Google Antigravity | `AGENTS.md` in the workspace folder and each parent folder up to the repository root; no frontmatter, always active. | [Antigravity rules](https://antigravity.google/docs/rules/) |
