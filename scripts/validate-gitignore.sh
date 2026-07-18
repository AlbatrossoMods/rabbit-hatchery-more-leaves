#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_root"

generated_paths=(
  "src/RabbitHatcheryMod/bin/Release/net6/RabbitHatcheryMod.dll"
  "src/RabbitHatcheryMod/obj/project.assets.json"
  "dist/RabbitHatcheryMod-0.1.0.zip"
  "src/RabbitHatcheryMod/_RedLoader/RedLoader.dll"
)

for generated_path in "${generated_paths[@]}"; do
  if git check-ignore --no-index -q "$generated_path"; then
    echo "Ignored: $generated_path"
  else
    echo "ERROR: generated path is not ignored: $generated_path" >&2
    exit 1
  fi
done

echo "Generated-file ignore rules are valid."
