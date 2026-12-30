# AGENTS.md

Project rules for `vesper` (formerly `red-bat`).

## Narrow promise and stop condition

- Promise: `vesper` should match `bat`'s default TTY behavior (terminal width,
  grid/wrapping, pager, and theme colors) for common text, code, and Markdown
  files, verified against `/usr/bin/bat` on this machine.
- Stop condition: the default TTY comparison on the parity fixtures and
  representative Markdown/code files passes per-character, and the full
  test/parity suite is green. Documented reference-grammar quirks do not block
  completion. Do not expand into unbounded full-grammar parity work without an
  explicit new scope promise and stop condition.
- Use `/usr/bin/bat` as the external oracle. Inspect both outputs and extract
  ground truth before patching; do not guess behavior from a single sample.

## Verification gate

Before calling a change done:

1. Run `blood check`.
2. Run `blood test --release`.
3. Run `tools/parity.sh` (structural and per-character ANSI comparisons).
4. Compare relevant default TTY output against `/usr/bin/bat` directly.
5. Check `git status` and `git log` yourself; keep commits scoped.

For features outside the promise, prefer a thin fallback or documented gap over
silently claiming drop-in compatibility.
