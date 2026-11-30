{ pkgs, ... }:

# Chromium-based daily driver. Covers the Zen workflow that motivated the
# switch (vertical tabs, workspaces, tab stacks, tab tiling) while running
# Blink, so Chrome Web Store extensions and Chromium-only pages work.
# Wayland: NIXOS_OZONE_WL=1 is set in nix/modules/default.nix; the ozone hint
# below keeps the launcher Wayland-native too.

{
  nixpkgs.config.allowUnfree = true;

  home.packages = [
    (pkgs.vivaldi.override {
      proprietaryCodecs = true;
      inherit (pkgs) vivaldi-ffmpeg-codecs;
      commandLineArgs = "--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations";
      # DRM streaming (Netflix/Spotify) needs Widevine; uncomment both lines
      # and rebuild if a site asks for it. Some reports have it breaking
      # startup on older package revisions, so it is opt-in.
      # enableWidevine = true;
      # inherit (pkgs) widevine-cdm;
    })
  ];
}
