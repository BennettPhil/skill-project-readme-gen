# Examples

> Concrete, copy-paste-ready examples for project-readme-gen.

## Basic Usage

### Generate README for a Node.js Project

```bash
./scripts/run.sh /path/to/node-project
```

Output:
```markdown
# my-app

A sample Node.js application.

## Installation

npm install

## Usage

npm start

## Scripts

| Script | Description |
|--------|-------------|
| start | Start the application |
| test | Run tests |
| build | Build for production |

## License

MIT
```

### Generate README for a Python Project

```bash
./scripts/run.sh /path/to/python-project
```

Output:
```markdown
# my-tool

A Python CLI tool.

## Installation

pip install -e .

## Usage

python -m my_tool

## License

Apache-2.0
```

## JSON Sections Only

```bash
./scripts/run.sh --sections scripts --format text /path/to/project
```

## Error Handling

### Directory Not Found

```bash
./scripts/run.sh /nonexistent/path
```

Output:
```
Error: directory '/nonexistent/path' not found
```

Exit code: 2
