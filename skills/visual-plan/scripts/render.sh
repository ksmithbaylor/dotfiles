#!/usr/bin/env bash
# Renders a plan's Mermaid graph to a PNG beside it, named by a hash of its
# content, and points the Markdown files in the same folder at the new file.
# A new name on every change keeps previews from showing a cached older image.
#
# Usage: render.sh <graph.mmd> [<graph.mmd> ...]
set -euo pipefail
if [ $# -eq 0 ]; then
  echo "usage: render.sh <graph.mmd> [<graph.mmd> ...]" >&2
  exit 2
fi
for source in "$@"; do
  if [ ! -f "$source" ] || [ "${source%.mmd}" = "$source" ]; then
    echo "render.sh: not a .mmd file: $source" >&2
    exit 1
  fi
  (
    cd "$(dirname "$source")"
    base="$(basename "${source%.mmd}")"
    npx -y @mermaid-js/mermaid-cli@12.2.0 --quiet \
      --input "$base.mmd" --output "$base.png" --scale 4 --backgroundColor white
    hash="$(shasum -a 256 "$base.png" | cut -c1-8)"
    find . -maxdepth 1 -name "$base.*.png" ! -name "$base.$hash.png" -delete
    mv "$base.png" "$base.$hash.png"
    shopt -s nullglob
    docs=(./*.md)
    if [ ${#docs[@]} -gt 0 ]; then
      perl -pi -e "s/\Q$base\E(\.[0-9a-f]{8})?\.png/$base.$hash.png/g" "${docs[@]}"
    fi
    echo "$(pwd)/$base.$hash.png"
  )
done
