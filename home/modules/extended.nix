{ pkgs, ... }:
let
  pname = "buzz-desktop";
  version = "0.5.30";
  src = pkgs.fetchurl {
    url = "https://github.com/block/buzz/releases/download/desktop-v${version}/Buzz_${version}_amd64.AppImage";
    hash = "sha256-AAZc110TQPDucGamgOUgimlXw4mjquzBgvTwc6oWzZo=";
  };
  contents = pkgs.appimageTools.extractType2 { inherit pname version src; };
  buzz = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: with pkgs; [
      zstd elfutils webkitgtk_4_1 libsoup_3 glib-networking libayatana-appindicator
      gst_all_1.gstreamer gst_all_1.gst-plugins-base gst_all_1.gst-plugins-good gst_all_1.gst-libav
    ];
    profile = ''
      export GST_PLUGIN_SYSTEM_PATH_1_0=/usr/lib64/gstreamer-1.0:/usr/lib/gstreamer-1.0:/usr/lib32/gstreamer-1.0
      export GST_PLUGIN_PATH="$GST_PLUGIN_SYSTEM_PATH_1_0"
    '';
    extraInstallCommands = ''
      install -Dm444 ${contents}/Buzz.desktop $out/share/applications/Buzz.desktop
      install -Dm444 ${contents}/buzz-desktop.png $out/share/icons/hicolor/256x256/apps/buzz-desktop.png
    '';
  };
in {
  imports = [
    ../modules/easyeffects.nix
    ../modules/fastfetch.nix
    ../modules/ghostty.nix
    ../modules/go.nix
    ../modules/lazydocker.nix
    ../modules/lmstudio.nix
  ];
  home.packages = [ pkgs.mattermost-desktop buzz ];
}
