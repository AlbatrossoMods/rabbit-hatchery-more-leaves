#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
errors=0

report_error() {
  echo "ERROR: $1" >&2
  errors=1
}

echo "Project: $project_root"
echo "OS: $(uname -s) $(uname -m)"

dotnet_command="${DOTNET_CMD:-dotnet}"
dotnet_available=0
if [[ "$dotnet_command" == */* ]]; then
  [[ -x "$dotnet_command" ]] && dotnet_available=1
elif command -v "$dotnet_command" >/dev/null 2>&1; then
  dotnet_available=1
fi

if [[ "$dotnet_available" -eq 1 ]]; then
  echo ".NET command: $dotnet_command"
  echo ".NET SDK: $("$dotnet_command" --version)"
  if "$dotnet_command" --list-sdks | awk -F. '$1 == 6 { found = 1 } END { exit found ? 0 : 1 }'; then
    echo ".NET 6 SDK: available"
  else
    report_error ".NET 6 SDK is required by the official RedLoader template."
  fi
else
  report_error "dotnet command is unavailable: $dotnet_command"
fi

for tool_name in git jq zip unzip; do
  if command -v "$tool_name" >/dev/null 2>&1; then
    echo "$tool_name: $(command -v "$tool_name")"
  else
    report_error "$tool_name is required by the project scripts."
  fi
done

if [[ -z "${SOTF_GAME_DIR:-}" ]]; then
  report_error "SOTF_GAME_DIR is not set."
elif [[ ! -d "$SOTF_GAME_DIR" ]]; then
  report_error "SOTF_GAME_DIR does not exist: $SOTF_GAME_DIR"
elif [[ ! -f "$SOTF_GAME_DIR/SonsOfTheForest.exe" ]]; then
  report_error "SOTF_GAME_DIR must contain SonsOfTheForest.exe: $SOTF_GAME_DIR"
else
  echo "SOTF_GAME_DIR: $SOTF_GAME_DIR"
  echo "Game executable: found"
fi

if [[ "$errors" -ne 0 ]]; then
  echo "Environment check failed." >&2
  exit 1
fi

echo "Environment check passed."
