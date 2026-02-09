#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: run.sh [OPTIONS] [PROJECT_DIR]"
  echo ""
  echo "Generate a README.md from project metadata."
  echo ""
  echo "Options:"
  echo "  --format FORMAT     Output format: markdown (default), text"
  echo "  --sections LIST     Comma-separated sections: title,description,install,usage,scripts,license,structure"
  echo "  --output FILE       Write to file instead of stdout"
  echo "  --help              Show this help"
}

FORMAT="markdown"
SECTIONS="all"
OUTPUT=""
PROJECT_DIR="."

while [ $# -gt 0 ]; do
  case "$1" in
    --help) usage; exit 0 ;;
    --format) FORMAT="$2"; shift 2 ;;
    --sections) SECTIONS="$2"; shift 2 ;;
    --output) OUTPUT="$2"; shift 2 ;;
    *) PROJECT_DIR="$1"; shift ;;
  esac
done

if [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: directory '$PROJECT_DIR' not found" >&2
  exit 2
fi

RESULT=$(python3 -c "
import os, json, sys, re

project_dir = '$PROJECT_DIR'
fmt = '$FORMAT'
sections_arg = '$SECTIONS'

sections = sections_arg.split(',') if sections_arg != 'all' else ['title','description','install','usage','scripts','license','structure']

# Detect project type and read metadata
metadata = {'name': os.path.basename(os.path.abspath(project_dir)), 'description': '', 'license': '', 'scripts': {}, 'install_cmd': '', 'usage_cmd': '', 'project_type': 'generic'}

# Node.js
pkg_json = os.path.join(project_dir, 'package.json')
if os.path.isfile(pkg_json):
    with open(pkg_json) as f:
        pkg = json.load(f)
    metadata['name'] = pkg.get('name', metadata['name'])
    metadata['description'] = pkg.get('description', '')
    metadata['license'] = pkg.get('license', '')
    metadata['scripts'] = pkg.get('scripts', {})
    metadata['install_cmd'] = 'npm install'
    metadata['usage_cmd'] = 'npm start' if 'start' in metadata['scripts'] else ''
    metadata['project_type'] = 'nodejs'

# Python
pyproject = os.path.join(project_dir, 'pyproject.toml')
setup_py = os.path.join(project_dir, 'setup.py')
requirements = os.path.join(project_dir, 'requirements.txt')
if os.path.isfile(pyproject):
    with open(pyproject) as f:
        content = f.read()
    name_match = re.search(r'name\s*=\s*\"([^\"]+)\"', content)
    desc_match = re.search(r'description\s*=\s*\"([^\"]+)\"', content)
    if name_match: metadata['name'] = name_match.group(1)
    if desc_match: metadata['description'] = desc_match.group(1)
    metadata['install_cmd'] = 'pip install -e .'
    metadata['project_type'] = 'python'
elif os.path.isfile(setup_py):
    metadata['install_cmd'] = 'pip install -e .'
    metadata['project_type'] = 'python'
elif os.path.isfile(requirements):
    metadata['install_cmd'] = 'pip install -r requirements.txt'
    metadata['project_type'] = 'python'

# Rust
cargo_toml = os.path.join(project_dir, 'Cargo.toml')
if os.path.isfile(cargo_toml):
    with open(cargo_toml) as f:
        content = f.read()
    name_match = re.search(r'name\s*=\s*\"([^\"]+)\"', content)
    desc_match = re.search(r'description\s*=\s*\"([^\"]+)\"', content)
    if name_match: metadata['name'] = name_match.group(1)
    if desc_match: metadata['description'] = desc_match.group(1)
    metadata['install_cmd'] = 'cargo build --release'
    metadata['usage_cmd'] = 'cargo run'
    metadata['project_type'] = 'rust'

# Go
go_mod = os.path.join(project_dir, 'go.mod')
if os.path.isfile(go_mod):
    with open(go_mod) as f:
        first_line = f.readline()
    mod_match = re.search(r'module\s+(\S+)', first_line)
    if mod_match:
        metadata['name'] = mod_match.group(1).split('/')[-1]
    metadata['install_cmd'] = 'go build'
    metadata['usage_cmd'] = 'go run .'
    metadata['project_type'] = 'go'

# Makefile scripts
makefile = os.path.join(project_dir, 'Makefile')
if os.path.isfile(makefile) and not metadata['scripts']:
    with open(makefile) as f:
        for line in f:
            match = re.match(r'^([a-zA-Z_-]+)\s*:', line)
            if match and not match.group(1).startswith('.'):
                metadata['scripts'][match.group(1)] = ''

# License
license_file = None
for name in ['LICENSE', 'LICENSE.md', 'LICENSE.txt', 'COPYING']:
    path = os.path.join(project_dir, name)
    if os.path.isfile(path):
        license_file = path
        break
if license_file and not metadata['license']:
    with open(license_file) as f:
        first_line = f.readline().strip()
    if 'MIT' in first_line: metadata['license'] = 'MIT'
    elif 'Apache' in first_line: metadata['license'] = 'Apache-2.0'
    elif 'GPL' in first_line: metadata['license'] = 'GPL'
    else: metadata['license'] = 'See LICENSE file'

# Build output
lines = []

if 'title' in sections:
    lines.append(f'# {metadata[\"name\"]}')
    lines.append('')

if 'description' in sections and metadata['description']:
    lines.append(metadata['description'])
    lines.append('')

if 'install' in sections and metadata['install_cmd']:
    lines.append('## Installation')
    lines.append('')
    lines.append(f'\`\`\`bash')
    lines.append(metadata['install_cmd'])
    lines.append(f'\`\`\`')
    lines.append('')

if 'usage' in sections and metadata['usage_cmd']:
    lines.append('## Usage')
    lines.append('')
    lines.append(f'\`\`\`bash')
    lines.append(metadata['usage_cmd'])
    lines.append(f'\`\`\`')
    lines.append('')

if 'scripts' in sections and metadata['scripts']:
    lines.append('## Scripts')
    lines.append('')
    lines.append('| Script | Description |')
    lines.append('|--------|-------------|')
    for name, desc in metadata['scripts'].items():
        lines.append(f'| {name} | {desc} |')
    lines.append('')

if 'structure' in sections:
    lines.append('## Project Structure')
    lines.append('')
    lines.append('\`\`\`')
    for item in sorted(os.listdir(project_dir))[:20]:
        if item.startswith('.'):
            continue
        path = os.path.join(project_dir, item)
        prefix = '  ' if os.path.isdir(path) else ''
        suffix = '/' if os.path.isdir(path) else ''
        lines.append(f'{prefix}{item}{suffix}')
    lines.append('\`\`\`')
    lines.append('')

if 'license' in sections and metadata['license']:
    lines.append('## License')
    lines.append('')
    lines.append(metadata['license'])
    lines.append('')

print('\n'.join(lines).rstrip())
")

if [ -n "$OUTPUT" ]; then
  echo "$RESULT" > "$OUTPUT"
  echo "README written to $OUTPUT"
else
  echo "$RESULT"
fi
