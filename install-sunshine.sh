#!/bin/bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ -f "$script_dir/install.sh" ]]; then
    exec bash "$script_dir/install.sh" "$@"
fi

curl -fsSL https://raw.githubusercontent.com/Home-servers-lite/batocera-remote-desktop/main/install.sh | bash -s -- "$@"
