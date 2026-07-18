#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required_files=(
  "$project_root/.gitignore"
  "$project_root/README.md"
  "$project_root/docs/COMPATIBILITY.md"
  "$project_root/RabbitHatcheryMod.sln"
  "$project_root/src/RabbitHatcheryMod/RabbitHatcheryMod.csproj"
  "$project_root/src/RabbitHatcheryMod/manifest.json"
  "$project_root/src/RabbitHatcheryMod/RabbitHatcheryMod.cs"
  "$project_root/src/RabbitHatcheryMod/RabbitHatcheryFeature.cs"
  "$project_root/src/RabbitHatcheryMod/ModConfiguration.cs"
  "$project_root/scripts/check-env.sh"
  "$project_root/scripts/restore.sh"
  "$project_root/scripts/crossover-dotnet.sh"
  "$project_root/scripts/build-debug.sh"
  "$project_root/scripts/build-release.sh"
  "$project_root/scripts/package.sh"
  "$project_root/scripts/deploy.sh"
  "$project_root/scripts/clean.sh"
  "$project_root/scripts/validate-manifest.sh"
  "$project_root/scripts/validate-archive.sh"
  "$project_root/scripts/validate-gitignore.sh"
  "$project_root/scripts/verify.sh"
)

for required_file in "${required_files[@]}"; do
  if [[ ! -f "$required_file" ]]; then
    echo "Missing required file: $required_file" >&2
    exit 1
  fi
done

echo "Project structure is valid."
