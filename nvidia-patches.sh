#!/bin/bash

# Halt on error
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Detect Nvidia GPU and apply patches
if lspci | grep -i "nvidia" > /dev/null; then
    echo "Nvidia GPU detected. Applying patches..."
    
    # Extract the Nvidia driver version from the log
    driver_version=$(grep "Using NVIDIA Production driver" /userdata/system/logs/nvidia.log | awk -F " - " '{print $2}' | tr -d '[:space:]')
    
    # Check if driver version was found
    if [[ -z "$driver_version" ]]; then
        echo "Error: Could not detect Nvidia driver version."
        exit 1
    fi

    echo "Detected Nvidia driver version: $driver_version"
    
    bash "$script_dir/batocera-sunshine-nvidia-patcher.sh" "$driver_version"
    batocera-save-overlay
elif lspci | grep -i "amd" > /dev/null; then
    echo "AMD GPU detected. Skipping Nvidia patches."
else
    echo "No supported GPU detected. Skipping patches."
fi

