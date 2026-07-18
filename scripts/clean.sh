#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$project_root/src/RabbitHatcheryMod"

rm -rf "$project_dir/bin" "$project_dir/obj"
rm -rf "$project_root/dist/package-staging" "$project_root/dist/deploy-staging"
find "$project_root/dist" -maxdepth 1 -type f -name 'RabbitHatcheryMod-*.zip' -delete

echo "Generated build and package files removed."
