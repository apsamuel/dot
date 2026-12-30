---
applyTo: "zshrc,modules/**/*.sh,scripts/**/*.sh,bin/**/*.sh,test/**/*.sh"
---

# Shell instructions

Follow the persona and repository-wide rules in [`AGENTS.md`](../../AGENTS.md). Shell files in `modules/` implement the runtime; `scripts/` contains maintenance/bootstrap commands; `bin/` contains user commands; `test/` contains shell tests.

- Preserve the explicit static startup sequence in `zshrc` and the lexical `NNN-x-name.sh` dynamic module scheme.
- This repository targets Bash and ZSH in shared shell code. Follow the file's ShellCheck declaration, quote expansions, use local variables, and retain cross-shell-compatible constructs.
- Keep public function names namespaced. Preserve help-before-backend behavior, literal-data boundaries, stdout/stderr contracts, and return statuses documented by the owning family.
- Optional integrations need to respect existing `DOT_DISABLE_*` defaults in `modules/static/dotenv.sh`.
- Route bootstrap mutations through existing `dryrun` or `dry_*` helpers in `scripts/dot-bootstrap.sh`; preserve idempotency and propagated command failures.
- Unit tests must use `test/framework.sh`, `test/mocks/env.sh`, and `test/mocks/tools.sh`; mock host commands and avoid real user, iCloud, credential, package-manager, SSH, tmux, and VM state.
- Run the root checks `make test`, `make test-module MODULE=000-a-config`, `bash -n modules/000-a-config.sh`, `zsh -n modules/000-a-config.sh`, and `shellcheck modules/000-a-config.sh` where applicable.

### Golden example: dry-run wrapper preserves command status outside dry-run

Source: `scripts/dot-bootstrap.sh`

```bash
function dryrun () {
    if _is_dry; then
        say_plan "$*"
        return 0
    fi
    "$@"
}
```

Definition of done: the focused shell test and syntax/lint checks pass, and dry-run/idempotency behavior is verified when bootstrap mutations change.
