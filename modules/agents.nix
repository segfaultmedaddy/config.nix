{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.agents;
in
{
  options.programs.agents = {
    rules = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      example = {
        style = "Prefer small, focused commits.";
      };
      description = "Markdown rules loaded into every session of every coding agent, keyed by name.";
    };

    skills = lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      example = lib.literalExpression "{ release = ./skills/release; }";
      description = "Skill directories offered to every coding agent, keyed by name.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.rules != { }) {
      programs.claude-code.rules = cfg.rules;
      # Codex reads a single global instructions file.
      programs.codex.context = lib.concatStringsSep "\n" (lib.attrValues cfg.rules);
      programs.opencode2.settings.instructions = lib.mapAttrsToList (
        name: text: "${pkgs.writeText "${name}.md" text}"
      ) cfg.rules;
      # Modular Antigravity rules are discarded without a valid trigger.
      home.file = lib.mkIf config.programs.antigravity-cli.enable (
        lib.mapAttrs' (
          name: text:
          lib.nameValuePair "./.gemini/config/rules/${name}.md" {
            text = ''
              ---
              trigger: always_on
              ---

              ${text}'';
          }
        ) cfg.rules
      );
    })

    {
      # OpenCode also loads Claude Code's skills, so it needs no copy of its own.
      programs.claude-code.skills = cfg.skills;
      programs.codex.skills = cfg.skills;
      programs.antigravity-cli.skills = cfg.skills;
    }
  ];
}
