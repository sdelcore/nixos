{ pkgs, ... }:
let
  pname = "buzz-desktop";
  version = "1.0.11";
  src = pkgs.fetchurl {
    url = "https://github.com/block/buzz-app/releases/download/v${version}/Buzz_${version}_x86_64.AppImage";
    hash = "sha256-/kGHsMtwbPA32oAaSFqzXUhd8caMHB4Bn+mKlZZT/vY=";
  };
  contents = pkgs.appimageTools.extractType2 {
    inherit pname version src;
    # Use the FHS OpenSSL so GStreamer plugins can load against the same version.
    postExtract = "rm $out/usr/lib/libcrypto.so.3";
  };
  buzz = pkgs.appimageTools.wrapAppImage {
    inherit pname version;
    src = contents;
    extraPkgs = pkgs: with pkgs; [
      zstd elfutils webkitgtk_4_1 libsoup_3 glib-networking libayatana-appindicator
      gst_all_1.gstreamer gst_all_1.gst-plugins-base gst_all_1.gst-plugins-good gst_all_1.gst-libav
    ];
    profile = ''
      export GST_PLUGIN_SYSTEM_PATH_1_0=/usr/lib64/gstreamer-1.0:/usr/lib/gstreamer-1.0:/usr/lib32/gstreamer-1.0
      export GST_PLUGIN_PATH="$GST_PLUGIN_SYSTEM_PATH_1_0"
    '';
    extraInstallCommands = ''
      install -Dm444 '${contents}/Buzz Foundation.desktop' $out/share/applications/Buzz.desktop
      substituteInPlace $out/share/applications/Buzz.desktop \
        --replace-fail 'Exec=Buzz' 'Exec=buzz-desktop' \
        --replace-fail 'Name=Buzz Foundation' 'Name=Buzz'
      install -Dm444 ${contents}/Buzz.png $out/share/icons/hicolor/256x256/apps/Buzz.png
    '';
  };
in {
  home.packages = [ buzz (pkgs.writeShellScriptBin "buzz-kaneo" ''
    exec ${pkgs.python3}/bin/python3 ${./buzz-kaneo/task.py}
  '') ];
  xdg.dataFile."buzz-plugins/kaneo/manifest.json".source = ./buzz-kaneo/manifest.json;
  xdg.dataFile."buzz-plugins/kaneo/plugin.js".source = ./buzz-kaneo/plugin.js;
}
