#!/bin/bash
set -euo pipefail

if [[ $(uname -m) != x86_64 ]] || ! command -v batocera-services >/dev/null; then
    echo "This installer requires Batocera x86_64." >&2
    exit 1
fi

version=1.76.1
archive="tailscale_${version}_amd64"
app_dir=/userdata/tailscale
service_dir=/userdata/system/services
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
service_source="$script_dir/services/tailscale"
if [[ ! -f "$service_source" ]]; then
    echo "Run install-tailscale.sh from a local copy of the project." >&2
    exit 1
fi
bash -n "$service_source"

tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT

curl -fsSL "https://pkgs.tailscale.com/stable/$archive.tgz" -o "$tmp_dir/tailscale.tgz"
tar -xf "$tmp_dir/tailscale.tgz" -C "$tmp_dir"
mkdir -p "$app_dir" "$service_dir"
if [[ -x "$service_dir/tailscale" ]]; then
    batocera-services stop tailscale
fi
install -m 755 "$tmp_dir/$archive/tailscale" "$tmp_dir/$archive/tailscaled" "$app_dir"
install -m 755 "$service_source" "$service_dir/tailscale"
batocera-services enable tailscale
batocera-services start tailscale
echo "To connect this device to your Tailscale network, run /userdata/tailscale/tailscale up"
