---
applyTo: "bin/*.py"
---

# Python instructions

Follow [`AGENTS.md`](../../AGENTS.md). Python in this repository is a set of standalone utilities under `bin/`, not a single package. `bin/generate-brewfile.py` is the generator used by `make brewfile` and `make brewfile-check`; `bin/ivm.py` selects and dispatches VM backends.

- Preserve each script's existing CLI, validation, exit behavior, and output shape. Use the argument and subprocess patterns already present in the relevant script.
- `generate-brewfile.py` reads `.dependencies.yml`; keep its output deterministic and do not hand-edit generated `data/Brewfile` files.
- The repository has no Python test target in the inspected manifests. Do not claim tests passed unless an actual relevant test was run.
- Use `make brewfile-check` to verify generated bundle parity after generator or manifest changes. For other Python changes, identify an existing focused verification from the script's documented CLI before reporting completion.

### Golden example: validate manifest shape at the input boundary

Source: `bin/generate-brewfile.py`

```python
def load_manifest(path: Path) -> dict[str, Any]:
    try:
        raw = yaml.safe_load(path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise SystemExit(f"Manifest not found: {path}") from exc
    except yaml.YAMLError as exc:
        raise SystemExit(f"Invalid YAML in {path}: {exc}") from exc

    if not isinstance(raw, dict):
        raise SystemExit(f"Manifest must be a mapping at top-level: {path}")
    return raw
```

Definition of done: the relevant CLI behavior is checked, generated bundle parity is verified when applicable, and no new dependency is added without an explicit need.
