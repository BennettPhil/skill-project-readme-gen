---
name: project-readme-gen
description: Generate README.md files from project metadata by scanning directory contents and package manifests.
version: 0.1.0
license: Apache-2.0
---

# Project README Generator

Generate README.md files automatically by scanning a project directory for metadata, scripts, and structure.

## Quick Start

```bash
./scripts/run.sh /path/to/my-project
```

## Reference Index

| Document | Description |
|----------|-------------|
| [API Reference](references/api.md) | Complete interface documentation with all flags and exit codes |
| [Usage Guide](references/usage-guide.md) | Step-by-step walkthrough with common tasks |
| [Examples](references/examples.md) | Copy-paste-ready examples for various project types |

## Implementation

The main script is `scripts/run.sh`. It scans a project directory for package manifests (package.json, pyproject.toml, Cargo.toml, go.mod), Makefiles, LICENSE files, and directory structure, then assembles a README in markdown format.
