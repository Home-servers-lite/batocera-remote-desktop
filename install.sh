#!/bin/bash
set -euo pipefail

if (( $# > 1 )) || [[ -n "${1:-}" && "$1" != --offline ]]; then
    echo "Usage: bash install.sh [--offline]" >&2
    exit 1
fi

if [[ $(uname -m) != x86_64 ]] || ! command -v batocera-services >/dev/null; then
    echo "This installer requires Batocera x86_64." >&2
    exit 1
fi

app_dir=/userdata/system/add-ons/sunshine
service_dir=/userdata/system/services
release_url=https://github.com/SunshineStream/Sunshine/releases/download/v2026.914.233613/Sunshine_2026.914.233613_x86_64.AppImage
release_sha256=6f80297a853bcf8cda114ff131b5c0a8c9a4d96a2a9c3dee1f04c39c54206846
repo_url=https://raw.githubusercontent.com/Home-servers-lite/batocera-remote-desktop/main
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

service_source="$script_dir/services/sunshine"

if [[ "${1:-}" == --offline ]] &&
    [[ ! -f "$script_dir/sunshine.AppImage" || ! -f "$service_source" ]]; then
    echo "Offline installation requires sunshine.AppImage and services/sunshine in the project directory." >&2
    exit 1
fi

echo "Installing Sunshine..."
mkdir -p "$app_dir" "$service_dir" /userdata/system/logs
app_tmp=$(mktemp "$app_dir/.sunshine.AppImage.XXXXXX")
trap 'rm -f -- "$app_tmp" "${service_tmp:-}"' EXIT
service_tmp=$(mktemp "$service_dir/.sunshine.XXXXXX")

if [[ "${1:-}" == --offline ]]; then
    cp "$script_dir/sunshine.AppImage" "$app_tmp"
else
    curl -fsSL "$release_url" -o "$app_tmp"
    printf '%s  %s\n' "$release_sha256" "$app_tmp" | sha256sum -c -
fi
chmod 755 "$app_tmp"

if [[ -f "$service_source" ]]; then
    cp "$service_source" "$service_tmp"
else
    curl -fsSL "$repo_url/services/sunshine" -o "$service_tmp"
fi
bash -n "$service_tmp"
chmod 755 "$service_tmp"

if [[ -x "$service_dir/sunshine" ]]; then
    batocera-services stop sunshine
fi
mv -f "$app_tmp" "$app_dir/sunshine.AppImage"
mv -f "$service_tmp" "$service_dir/sunshine"
batocera-services enable sunshine
batocera-services start sunshine

echo "Sunshine is installed. Open https://BATOCERA-IP:47990 to set up Moonlight pairing."
