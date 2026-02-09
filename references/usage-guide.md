# Usage Guide

> Step-by-step guide to using project-readme-gen.

## Prerequisites

- Python 3.6+
- A project directory with recognizable project files

## Getting Started

### Step 1: Generate a README

The simplest invocation — point it at a project directory:

```bash
./scripts/run.sh /path/to/my-project
```

This scans the directory for project metadata and outputs a README to stdout.

### Step 2: Save to File

```bash
./scripts/run.sh --output README.md /path/to/my-project
```

### Step 3: Select Specific Sections

```bash
./scripts/run.sh --sections title,description,install,license /path/to/my-project
```

## Common Tasks

### Generate for Current Directory

```bash
./scripts/run.sh
```

### Preview Before Saving

```bash
./scripts/run.sh | less
```

### Append to Existing README

```bash
./scripts/run.sh --sections scripts,structure >> README.md
```

## Supported Project Types

| Project Type | Detection File | Sections Available |
|-------------|---------------|-------------------|
| Node.js | package.json | All |
| Python | pyproject.toml, setup.py, requirements.txt | All |
| Rust | Cargo.toml | All |
| Go | go.mod | title, description, install, license |
| Generic | Any directory | title, structure, license |
