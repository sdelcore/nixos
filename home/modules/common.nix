{ inputs, config, ... }: {
  imports = [
    ./cli.nix # shared CLI toolset + catppuccin theme
    ./ssh.nix
    ./bottom.nix
    ./agent-skills/default.nix
    ./mcp.nix
    ./opencode/default.nix
    ./codex.nix
    ./omp.nix
    inputs.pi-config.homeManagerModules.default
    ./herdr.nix
    ./orca.nix
    ./claude-code/default.nix
    ./rofi.nix
    ./zen-browser.nix
  ];

  home.file.".pi/agent/AGENTS.md".source = ./claude-code/AGENTS.md;
  home.file.".pi/agent/mcp.json".text = builtins.toJSON {
    mcpServers = config.programs.mcp.servers // {
      browse = { command = "${config.home.homeDirectory}/.local/bin/browse"; args = [ "mcp" ]; };
    };
  };

}
