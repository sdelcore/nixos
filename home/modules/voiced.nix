{ inputs, pkgs, ... }:

let
  voiced = inputs.voiced.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [ ./voiced-client.nix ];
  systemd.user.services.voiced-backend = {
    Unit = {
      Description = "Voiced headless backend";
      Wants = [ "network-online.target" ];
      After = [ "network-online.target" ];
      StartLimitIntervalSec = "infinity";
      StartLimitBurst = 3;
    };
    Service = {
      # Keep the headless service's wrapper venv separate from the desktop client's.
      Environment = [
        "XDG_DATA_HOME=%h/.local/share/voiced-backend"
        "HF_HOME=%h/.cache/huggingface"
        "HF_HUB_CACHE=%h/.cache/huggingface/hub"
        "HF_HUB_OFFLINE=1"
        "TRANSFORMERS_OFFLINE=1"
        "TRANSFORMERS_CACHE=%h/.cache/huggingface/hub"
        "HF_DATASETS_OFFLINE=1"
        "HF_HUB_DISABLE_TELEMETRY=1"
        "UV_OFFLINE=1"
        "PIP_NO_INDEX=1"
      ];
      ExecStart = "${voiced}/bin/voiced server --host 0.0.0.0 --port 8765";
      Restart = "on-failure";
      RestartSec = "2min";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
