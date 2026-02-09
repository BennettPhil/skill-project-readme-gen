# API Reference

> Complete interface documentation for project-readme-gen.

## Commands

### `run.sh`

**Description**: Generate a README.md from project metadata by scanning the directory.

**Usage**:
```
./scripts/run.sh [OPTIONS] [PROJECT_DIR]
```

**Arguments**:
| Argument | Required | Description |
|----------|----------|-------------|
| `PROJECT_DIR` | No | Path to the project directory (default: current directory) |

**Options**:
| Option | Default | Description |
|--------|---------|-------------|
| `--format` | `markdown` | Output format: markdown, text |
| `--sections` | `all` | Comma-separated list of sections to include |
| `--output` | `stdout` | Write to file instead of stdout |
| `--help` | - | Show usage information |

**Available Sections**:
- `title` — Project name from package.json, Cargo.toml, pyproject.toml, or directory name
- `description` — From package metadata or first paragraph of existing README
- `install` — Installation instructions based on detected package manager
- `usage` — Usage based on detected entry points or scripts
- `scripts` — Available scripts from package.json, Makefile, etc.
- `license` — License from LICENSE file or package metadata
- `structure` — Directory tree overview

**Exit Codes**:
| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | General error |
| 2 | Project directory not found |
