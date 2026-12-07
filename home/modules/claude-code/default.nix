{ inputs, lib, config, pkgs, ... }:

let
  commandsDir = ./commands;
  outputStylesDir = ./output-styles;

  # `hunk` (terminal diff viewer for reviewing agent-written changesets) is
  # only in nixpkgs unstable, not in the stable channel this host tracks.
  # Home Manager's `pkgs` does not carry the `unstable` overlay — that overlay
  # is applied at `nixpkgs.overlays` in mkSystem and `useGlobalPkgs` is never
  # set — so `pkgs.unstable.hunk` is not available here. Import the unstable
  # input directly, the same way nix/modules/software/localllm/ does.
  unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };

  readDirSafe = path:
    if builtins.pathExists path then builtins.readDir path else { };

  # Skills are managed by the shared agent-skills module so they're picked up
  # by Claude, opencode, and OMP from a single source.

  # Auto-discover commands: every *.md file in ./commands
  commandFileNames = lib.filterAttrs
    (name: type: type == "regular" && lib.hasSuffix ".md" name)
    (readDirSafe commandsDir);

  commandEntries = lib.mapAttrs'
    (name: _: lib.nameValuePair ".claude/commands/${name}" {
      source = commandsDir + "/${name}";
    })
    commandFileNames;

  # Auto-discover output styles: every *.md file in ./output-styles
  outputStyleFileNames = lib.filterAttrs
    (name: type: type == "regular" && lib.hasSuffix ".md" name)
    (readDirSafe outputStylesDir);

  outputStyleEntries = lib.mapAttrs'
    (name: _: lib.nameValuePair ".claude/output-styles/${name}" {
      source = outputStylesDir + "/${name}";
    })
    outputStyleFileNames;

  # Base Claude Code settings, merged into ~/.claude/settings.json via jq.
  # Using a merge rather than a symlink preserves user and host settings.
  #
  # `outputStyle` must match the style's `name:` frontmatter, not the file
  # name. The style carries the Simplified Technical English rules that used
  # to live in CLAUDE.md; the system prompt holds them better than a memory
  # file does.
  settingsAttrs = {
    attribution = {
      commit = "";
      pr = "";
    };
    outputStyle = "Simplified Technical English";
  };
  settingsJson = builtins.toJSON settingsAttrs;
  settingsFile = "${config.home.homeDirectory}/.claude/settings.json";
in
{
  home.packages = (with pkgs; [
    yq
    jq
    ripgrep
    curl
  ]) ++ [
    unstable.hunk
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.file = {
    # Keep directories
    ".claude/.keep".text = "";
    ".claude/projects/.keep".text = "";
    ".claude/todos/.keep".text = "";
    ".claude/statsig/.keep".text = "";

    # Claude Code and other agents share one user instruction file.
    ".claude/AGENTS.md".source = ./AGENTS.md;
    ".claude/CLAUDE.md".source = ./AGENTS.md;
    ".claude/agents/orchestrate-scout.md".text = ''
      ---
      name: orchestrate-scout
      description: Read-only exploration for delegated orchestration tasks.
      tools: Read, Glob, Grep
      model: haiku
      ---
      Investigate the assigned scope and report evidence, relevant paths, and risks. Do not edit files.
    '';
    ".claude/agents/orchestrate-worker.md".text = ''
      ---
      name: orchestrate-worker
      description: Implements a bounded delegated task with verification.
      model: sonnet
      ---
      Complete the assigned scope, verify the result, and report changes, checks, and unresolved risks.
    '';
  } // commandEntries // outputStyleEntries;

  # Deep-merge base settings into ~/.claude/settings.json on every activation.
  # Preserves user-added keys (effortLevel, enabledPlugins, etc.) and any
  # keys set by downstream activation scripts.
  home.activation.claudeSettings =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p "$(dirname "${settingsFile}")"
      if [ -f "${settingsFile}" ]; then
        ${pkgs.jq}/bin/jq --argjson new '${settingsJson}' '. * $new' \
          "${settingsFile}" > "${settingsFile}.tmp" \
          && mv "${settingsFile}.tmp" "${settingsFile}"
      else
        echo '${settingsJson}' | ${pkgs.jq}/bin/jq . > "${settingsFile}"
      fi
    '';

  # Install Claude Code via native installer
  home.activation.installClaudeCode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${pkgs.curl}/bin:${pkgs.wget}/bin:$PATH"
    if [ ! -f "$HOME/.local/bin/claude" ]; then
      echo "Installing Claude Code..."
      ${pkgs.curl}/bin/curl -fsSL https://claude.ai/install.sh | ${pkgs.bash}/bin/bash -s -- stable
    else
      echo "Claude Code is already installed at $HOME/.local/bin/claude"
    fi
  '';
}
