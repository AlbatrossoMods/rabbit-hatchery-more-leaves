#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$script_dir/validate-project.sh"
"$script_dir/validate-manifest.sh"
"$script_dir/validate-gitignore.sh"
"$script_dir/check-env.sh"
"$script_dir/restore.sh"
"$script_dir/build-release.sh"
"$script_dir/package.sh"
"$script_dir/validate-archive.sh"

echo "Full verification passed."
