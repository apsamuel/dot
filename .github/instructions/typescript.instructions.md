---
applyTo: "data/sbom/src/**/*.ts"
---

# TypeScript instructions

Follow [`AGENTS.md`](../../AGENTS.md). `data/sbom/src/` implements the VS Code SBOM extension: `extension.ts` wires commands and providers, `services/syft.ts` invokes Syft, and `services/osv.ts` batches OSV.dev queries. `tsconfig.json` enables strict mode and `noImplicitReturns`.

- Preserve VS Code command IDs and the extension's user-visible error/reporting behavior.
- Invoke Syft through the existing `execFile` wrapper, not a shell command string.
- Preserve component-to-response mapping and HTTP status/parse error semantics in `services/osv.ts`. Do not add retry, timeout, or response defaults without a requirement and matching tests.
- `package.json` declares compile and lint scripts but no test script. Use those declared checks; do not claim a test suite ran.

### Golden example: pass fixed arguments to Syft without shell interpolation

Source: `data/sbom/src/services/syft.ts`

```typescript
  try {
    await execFileAsync(syftPath, [
      'scan',
      targetPath,
      '-o',
      `${format}=${outputPath}`
    ]);
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : String(err);
    throw new Error(`syft scan failed: ${msg}`);
  }
```

Definition of done: `cd data/sbom && npm run compile` and `cd data/sbom && npm run lint` pass.
