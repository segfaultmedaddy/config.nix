{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.atuin;
  agents =
    lib.optional config.programs.codex.enable "codex"
    ++ lib.optional config.programs.claude-code.enable "claude-code";

  opencodePlugin =
    pkgs.runCommandLocal "atuin-opencode-plugin.ts"
      {
        nativeBuildInputs = [
          cfg.package
          config.programs.opencode2.package
        ];
      }
      ''
        export HOME="$TMPDIR/home"
        export XDG_CONFIG_HOME="$HOME/.config"
        mkdir -p "$XDG_CONFIG_HOME"

        # Atuin selects its hook by running `opencode --version` on PATH.
        atuin setup --only --agent-history --agents opencode

        plugin="$XDG_CONFIG_HOME/opencode/plugins/atuin.ts"
        grep -q '^export default ' "$plugin" || {
          echo 'Atuin did not generate an OpenCode V2 plugin' >&2
          exit 1
        }
        install -Dm644 "$plugin" "$out"
      '';
in
{
  options.programs.atuin.agentHistory.enable =
    lib.mkEnableOption "Atuin command history for OpenCode, Codex and Claude Code";

  config = lib.mkIf (cfg.enable && cfg.agentHistory.enable) {
    xdg.configFile."opencode/plugins/atuin.ts".source = opencodePlugin;

    # Merge with existing hooks after Home Manager writes the mutable settings.
    # Codex keys hook trust by the absolute path and position in hooks.json.
    home.activation.atuinAgentHistory = lib.mkIf (agents != [ ]) (
      lib.hm.dag.entryAfter [ "codexMutableSettings" "claudeCodeSettings" ] ''
        run ${lib.getExe cfg.package} setup --only --agent-history --agents ${lib.concatStringsSep "," agents}
      ''
    );
  };
}
