#!/usr/bin/env bash
set -euo pipefail

configuration="${1:-}"
if [[ "$configuration" != "Debug" && "$configuration" != "Release" ]]; then
  echo "Usage: $0 Debug|Release" >&2
  exit 2
fi

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
solution_path="$project_root/RabbitHatcheryMod.sln"

dotnet_command="${DOTNET_CMD:-dotnet}"
dotnet_available=0
if [[ "$dotnet_command" == */* ]]; then
  [[ -x "$dotnet_command" ]] && dotnet_available=1
elif command -v "$dotnet_command" >/dev/null 2>&1; then
  dotnet_available=1
fi

if [[ "$dotnet_available" -ne 1 ]]; then
  echo "ERROR: dotnet command is unavailable for build: $dotnet_command" >&2
  exit 1
fi

game_dir="${SOTF_GAME_DIR_WIN:-${SOTF_GAME_DIR:-}}"
if [[ -z "$game_dir" ]]; then
  echo "ERROR: SOTF_GAME_DIR or SOTF_GAME_DIR_WIN is not set." >&2
  exit 1
fi

"$dotnet_command" build "$solution_path" \
  --configuration "$configuration" \
  --no-restore \
  -p:GameDir="$game_dir"
