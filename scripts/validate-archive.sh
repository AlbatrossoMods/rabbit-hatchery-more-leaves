#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manifest_path="$project_root/src/RabbitHatcheryMod/manifest.json"
mod_version="$(jq -r '.version' "$manifest_path")"
archive_path="$project_root/dist/RabbitHatcheryMod-$mod_version.zip"

if [[ ! -f "$archive_path" ]]; then
  echo "ERROR: archive does not exist: $archive_path" >&2
  exit 1
fi

actual_entries="$(unzip -Z1 "$archive_path" | awk '!/\/$/' | sort)"
expected_entries=$'Mods/RabbitHatcheryMod.dll\nMods/RabbitHatcheryMod/manifest.json'

if [[ "$actual_entries" != "$expected_entries" ]]; then
  echo "ERROR: archive contains unexpected files." >&2
  echo "Expected files:" >&2
  printf '%s\n' "$expected_entries" >&2
  echo "Actual files:" >&2
  printf '%s\n' "$actual_entries" >&2
  exit 1
fi

echo "Archive contents are valid: $archive_path"
