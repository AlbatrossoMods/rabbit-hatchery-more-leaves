#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manifest_path="$project_root/src/RabbitHatcheryMod/manifest.json"
schema_url="https://raw.githubusercontent.com/ToniMacaroni/RedLoader/main/MetadataSchema.json"

if ! command -v jq >/dev/null 2>&1; then
  echo "ERROR: jq is required for manifest validation." >&2
  exit 1
fi

jq -e . "$manifest_path" >/dev/null
jq -e --arg schema_url "$schema_url" '
  type == "object" and
  .["$schema"] == $schema_url and
  (.id | type == "string" and test("^[A-Za-z0-9_]+$")) and
  (.author | type == "string" and length > 0) and
  (.version | type == "string" and test("^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)(-[0-9A-Za-z-]+(\\.[0-9A-Za-z-]+)*)?(\\+[0-9A-Za-z-]+(\\.[0-9A-Za-z-]+)*)?$")) and
  (.description | type == "string" and length > 0) and
  (.url | type == "string" and test("^https?://")) and
  (.type == "Mod") and
  (.loaderVersion | type == "string" and test("^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)$"))
' "$manifest_path" >/dev/null

echo "Manifest structure is valid against the required RedLoader fields."
