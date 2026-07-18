#!/usr/bin/env bash
set -euo pipefail

mode="dry-run"
case "${1:-}" in
  "") ;;
  --apply) mode="apply" ;;
  *)
    echo "Usage: $0 [--apply]" >&2
    exit 2
    ;;
esac

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$project_root/src/RabbitHatcheryMod"
build_dir="$project_dir/bin/Release/net6"
assembly_path="$build_dir/RabbitHatcheryMod.dll"
manifest_path="$build_dir/manifest.json"

if [[ -z "${SOTF_GAME_DIR:-}" ]]; then
  echo "ERROR: SOTF_GAME_DIR is not set." >&2
  exit 1
fi
if [[ ! -f "$SOTF_GAME_DIR/SonsOfTheForest.exe" ]]; then
  echo "ERROR: SOTF_GAME_DIR must contain SonsOfTheForest.exe: $SOTF_GAME_DIR" >&2
  exit 1
fi
if [[ ! -f "$assembly_path" || ! -f "$manifest_path" ]]; then
  echo "ERROR: Release build output is missing. Run scripts/build-release.sh first." >&2
  exit 1
fi

target_mods_dir="$SOTF_GAME_DIR/Mods"
target_dll="$target_mods_dir/RabbitHatcheryMod.dll"
target_manifest="$target_mods_dir/RabbitHatcheryMod/manifest.json"

echo "Mode: $mode"
echo "Game directory: $SOTF_GAME_DIR"
echo "Would copy: $assembly_path -> $target_dll"
echo "Would copy: $manifest_path -> $target_manifest"

if [[ "$mode" == "dry-run" ]]; then
  echo "Dry-run complete. Re-run with --apply to copy files."
  exit 0
fi

mkdir -p "$target_mods_dir/RabbitHatcheryMod"
cp "$assembly_path" "$target_dll"
cp "$manifest_path" "$target_manifest"
echo "Deployment applied."
