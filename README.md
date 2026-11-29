# NixOS Configuration

Flake-based NixOS configurations for `dayman`, `nightman`, and `lab`, with shared system modules and Home Manager environments.

## Hosts

| Host | Role | Hardware | Notable configuration |
|------|------|----------|------------------------|
| `dayman` | Laptop | Intel CPU, NVIDIA GPU | NVMe (Disko), TLP, Thunderbolt, lid controls |
| `nightman` | Desktop | AMD CPU, NVIDIA GPU | NVMe and additional drives, triple monitors, virtualization |
| `lab` | SBC / lab box | — | SATA (Disko), minimal Hyprland; firewall disabled |

`testvm` is a throwaway GNOME VM target for testing host configurations; it is not a physical host.

## Agent tooling

Claude Code, OpenCode, Codex, OMP, Herdr, and Orca are managed with Home Manager. Shared skills live in `home/modules/agent-skills/skills/` and are linked for supported agents. `ai-usagebar` provides Claude and Codex usage in Waybar; OpenCode Go is available when configured.

NetBird clients use a loopback DNS listener on `127.0.0.153:53` so Tailscale's CGNAT filtering does not block local DNS replies. The NetBird service needs `CAP_NET_BIND_SERVICE` to bind that port.

## Voiced

Both `dayman` and `nightman` run the single Voiced desktop client. It records
locally and uses LiteLLM at `http://llm.ai.tap/v1` through the standalone Voiced
audio server on Nightman (`http://nightman.tap:8765/v1`). The configured models
are `nightman/stt-1` for transcription, `nightman/tts-1` for speech, and `realy`
for the assistant. These names must be available through LiteLLM.

The Home Manager hotkeys are `Super+R` for dictation and `Super+Shift+R` for
assistant push-to-talk. Client services read the LiteLLM API key from the local
secret `/var/lib/opnix/secrets/litellmApiKey` at startup; the key is not
embedded in the Nix store or written to logs. Nightman's standalone server
listens on `0.0.0.0:8765` to serve the LiteLLM audio routes. Deployment or
activation of these configuration changes requires explicit authorization.

## Browsers

`vivaldi` is the Chromium-based daily driver: vertical tabs, workspaces, tab stacks and
tab tiling cover the Zen workflow it replaces, and Blink runs Chrome Web Store extensions.
It is installed from `home/modules/vivaldi.nix`; Zen stays installed as the Firefox-based
fallback. `home/modules/xdg.nix` and `BROWSER` in `nix/modules/default.nix` both point at
Vivaldi, and `vivaldi` is listed in `1password/custom_allowed_browsers` so the desktop app
can hand links to its extension. The desktop-entry id is `vivaldi-stable.desktop`.

Browser automation (Hermes desktop, browser-harness, Browser Use) drives a Chromium-family
browser over CDP. Its Linux profile discovery covers Chrome, Chromium, Edge and Brave but
not Vivaldi's `~/.config/vivaldi`, so agent runs use `google-chrome` (still installed) or a
Vivaldi launched with `--remote-debugging-port=9222` and `BU_CDP_URL=http://127.0.0.1:9222`.

## Commands

```bash
just update                 # Update flake inputs
just build <host>           # Build a host without applying it
just switch                 # Apply the current host configuration
just deploy <host> <ip>     # Deploy to a remote host
just testvm <host>          # Build and boot a host configuration in a throwaway VM
just testvm-headless <host> # Same, headless with SSH on a forwarded port
just buildvm <host>         # Build and run the VM
just testvm-build <host>    # Build the VM only; do not run it
```

For initial setup, clone the repository, configure the machine's hardware, and build the intended host before applying it. Only switch a configuration when authorized and appropriate for that machine. Change the default password immediately with `passwd`.

Garbage collection runs daily with three-day retention.

Each host's `system.stateVersion` is set at installation and should not be changed during routine upgrades; it does not indicate the current NixOS release.

## Structure

```text
.
├── flake.nix              # Flake entry point and host definitions
├── nix/
│   ├── <host>.configuration.nix
│   ├── modules/           # Shared system modules
│   ├── disks/             # Disko layouts
│   ├── hardware/          # Host hardware configuration
│   ├── profiles/          # Reusable system profiles
│   └── users/             # User definitions
└── home/
    ├── <host>.nix         # Host Home Manager configuration
    ├── modules/            # Home Manager modules
    ├── configs/            # Application dotfiles
    ├── scripts/
    └── wallpapers/
```
