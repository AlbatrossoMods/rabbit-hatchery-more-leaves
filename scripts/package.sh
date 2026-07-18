#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$project_root/src/RabbitHatcheryMod"
build_dir="$project_dir/bin/Release/net6"
assembly_path="$build_dir/RabbitHatcheryMod.dll"
manifest_path="$build_dir/manifest.json"

if [[ ! -f "$assembly_path" || ! -f "$manifest_path" ]]; then
  echo "ERROR: Release build output is missing. Run scripts/build-release.sh first." >&2
  exit 1
fi

mod_version="$(jq -r '.version' "$project_dir/manifest.json")"
archive_path="$project_root/dist/RabbitHatcheryMod-$mod_version.zip"
staging_dir="$project_root/dist/package-staging"

rm -rf "$staging_dir"
mkdir -p "$staging_dir/Mods/RabbitHatcheryMod" "$project_root/dist"
cp "$assembly_path" "$staging_dir/Mods/RabbitHatcheryMod.dll"
cp "$manifest_path" "$staging_dir/Mods/RabbitHatcheryMod/manifest.json"
rm -f "$archive_path"

(cd "$staging_dir" && zip -q -r "$archive_path" Mods)
rm -rf "$staging_dir"

echo "Package created: $archive_path"
