# Batocera Remote Desktop

Sunshine streams games and the desktop from Batocera to Moonlight over your local network. This project supports Batocera on x86_64.

[Batocera](https://batocera.org/) is a Linux distribution for retro gaming.

## First installation

Run this from the Batocera terminal or over SSH:

```bash
curl -fsSLo /tmp/batocera-install.sh https://raw.githubusercontent.com/Home-servers-lite/batocera-remote-desktop/main/install.sh && bash /tmp/batocera-install.sh
```

The installer downloads the official x86_64 AppImage for Sunshine `v2026.914.233613` and verifies its SHA-256 checksum. [Sunshine release](https://github.com/SunshineStream/Sunshine/releases/tag/v2026.914.233613)

From a local copy of the project, run `bash install.sh`. To install the older bundled AppImage without internet access, run `bash install.sh --offline`.

1. Open `https://BATOCERA-IP:47990` on a device on the same network and create a Sunshine username and password.
2. Add Batocera's local IP address in Moonlight, then enter the PIN displayed by Moonlight in the Sunshine web interface.

Sunshine starts automatically when Batocera boots. Its log is at `/userdata/system/logs/sunshine.log`.

## Sunshine commands

| Action | Command |
| --- | --- |
| Install or reinstall from a local checkout | `bash install.sh` |
| Install the bundled AppImage offline | `bash install.sh --offline` |
| Check whether Sunshine is running | `/userdata/system/services/sunshine status` |
| Restart Sunshine | `/userdata/system/services/sunshine restart` |
| Check startup, display, and graphics | `/userdata/system/services/sunshine diagnose` |
| Follow the log while reproducing a problem | `tail -f /userdata/system/logs/sunshine.log` |

## Troubleshooting

- **Sunshine exits during startup.** The installer prints the latest log lines. Run the diagnostics command to check the AppImage and the local display.
- **Moonlight connects but shows a black screen.** Check the X11 socket reported by diagnostics and look for capture errors in the log. If the socket is missing, make sure the Batocera graphical session is running.
- **Sunshine reports an encoder error.** Check the reported GPU, its kernel driver, and the devices under `/dev/dri`. On NVIDIA, diagnostics also shows the driver version if `nvidia-smi` is available. The log shows which encoders Sunshine tried.

## Optional Tailscale setup

For access outside your local network, run these commands from a local copy of the project:

```bash
bash install-tailscale.sh
/userdata/tailscale/tailscale up
```

Sign in using the URL shown in the terminal, then add Batocera's Tailscale IP address in Moonlight.

## Optional NVIDIA patches

If needed, run `bash nvidia-patches.sh` from a local copy of the project. The script reads the NVIDIA driver version from the Batocera log.

## Script layout

- `install.sh` prepares and installs the AppImage and the Sunshine service. `install-sunshine.sh` forwards to it for compatibility.
- `services/sunshine` contains the Sunshine lifecycle commands and diagnostics. Run `bash -n services/sunshine` to check its syntax without running the installer.
- `install-tailscale.sh` installs the optional VPN and its service from `services/tailscale`.
- `nvidia-patches.sh` detects the NVIDIA driver version and calls `batocera-sunshine-nvidia-patcher.sh`.

## Possible improvements

- Test startup, reboot, and Moonlight streaming on physical Batocera systems with NVIDIA, AMD, and Intel graphics.
- Identify common capture and encoder errors in the log and suggest fixes based on the detected GPU.
- Check for new stable Sunshine releases and keep the previous AppImage available for rollback.
