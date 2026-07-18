#!/usr/bin/env bash
set -euo pipefail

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
  echo "ERROR: dotnet command is unavailable for restore: $dotnet_command" >&2
  exit 1
fi

game_dir="${SOTF_GAME_DIR_WIN:-${SOTF_GAME_DIR:-}}"
if [[ -n "$game_dir" ]]; then
  "$dotnet_command" restore "$solution_path" -p:GameDir="$game_dir"
else
  "$dotnet_command" restore "$solution_path"
fi
