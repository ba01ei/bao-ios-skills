#!/usr/bin/env bash
set -e

if [[ -z "${1:-}" ]]; then
  echo "Usage: $0 <destination>"
  echo "Example: $0 ~/.cursor/skills"
  exit 1
fi
DEST="$1"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

mkdir -p "$DEST"

for dir in */; do
  [[ "$dir" == .*/ ]] && continue
  name="${dir%/}"
  echo "Copying $name -> $DEST/$name"
  cp -R "$name" "$DEST/"
done

echo "Done. Installed to $DEST"
