#!/usr/bin/env bash
set -euo pipefail

: "${CROSSOVER_APP:?Set CROSSOVER_APP to the CrossOver.app path.}"

bottle_name="${CROSSOVER_BOTTLE:-Rabbit Hatchery Build}"
dotnet_executable="${CROSSOVER_DOTNET_EXE:-C:\\dotnet\\dotnet.exe}"
wine_path="$CROSSOVER_APP/Contents/SharedSupport/CrossOver/CrossOver-Hosted Application/wine"

if [[ ! -x "$wine_path" ]]; then
  echo "ERROR: CrossOver wine launcher not found: $wine_path" >&2
  exit 1
fi

exec env WINEDEBUG=-all "$wine_path" \
  --bottle "$bottle_name" \
  --no-gui \
  "$dotnet_executable" \
  "$@"
