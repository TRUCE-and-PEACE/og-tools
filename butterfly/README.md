---
title: Butterfly
homepage: https://github.com/aaryx/Butterfly
tagline: Local-first change impact analysis with evidence and explicit uncertainty.
version: v0.5.0b2
tags: [CLI, Python, Static Analysis, Developer Tools]
pip: butterfly-change-intelligence==0.5.0b2
---

Butterfly compares code changes, follows dependency paths, and reports potential
downstream consequences with supporting evidence. Analysis runs locally without
network access and does not execute the repository being analysed.

Requires **Python 3.11+** with `venv` and `pip`, plus **Git** for revision
comparisons. This is a **beta release**. The installer uses an isolated virtual
environment under your user directory; installation may download build tools.
The optional TypeScript/JavaScript backend requires separate setup documented in
the [project README](https://github.com/aaryx/Butterfly#readme).

### Get started

```sh
butterfly --version
butterfly --path /path/to/repository init
butterfly --path /path/to/repository doctor
butterfly --path /path/to/repository analyze --working-tree
```

### Review changes and impact

```sh
# Compare two Git revisions
butterfly --path /path/to/repository analyze --base HEAD~1 --head HEAD

# Inspect staged changes and export evidence
butterfly --path /path/to/repository analyze --staged --format json --output analysis.json

# Find dependents of a file
butterfly --path /path/to/repository impact --file src/example.py

# Require complete analysis for a decision
butterfly --path /path/to/repository analyze --working-tree --require-complete

butterfly analyze --help
```

Place `--path` before the subcommand. Exit code `1` means a policy violation;
`2` means invalid input; `3` means an operational failure; `4` means incomplete
analysis prevents a required decision. Unresolved relationships remain unknown;
an incomplete analysis is not a safety verdict.

### Update

```sh
# Linux / macOS
curl -fsSL https://opengadget.dev/butterfly | sh
```

```powershell
# Windows PowerShell
irm https://opengadget.dev/butterfly | iex
```
