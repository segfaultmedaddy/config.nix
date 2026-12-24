{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  hunkUnwrapped = inputs.hunk.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # `hunk gh` only reads its token from the environment, so borrow the one gh has stored.
  # Limited to that subcommand to keep the token out of every pager and difftool run.
  hunk = pkgs.symlinkJoin {
    name = "hunk";
    paths = [ hunkUnwrapped ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/hunk --run ${lib.escapeShellArg ''
        if [[ "''${1-}" == gh && -z "''${GH_TOKEN-}''${GITHUB_TOKEN-}" ]]; then
          GH_TOKEN=$(${lib.getExe config.programs.gh.package} auth token 2>/dev/null) && export GH_TOKEN
        fi
      ''}
    '';
  };
in
{
  imports = [ inputs.hunk.homeManagerModules.default ];

  # diff viewer
  programs.hunk = {
    enable = true;
    package = hunk;
    enableGitIntegration = true;
    settings = {
      mode = "split";
      agent_notes = true;
    };
  };
  # Codex ignores a symlinked SKILL.md, which is all the wrapped package has.
  programs.agents.skills.hunk-review = "${hunkUnwrapped}/skills/hunk-review";

  programs.git = {
    enable = true;

    signing.format = "openpgp";

    settings = {
      alias = {
        co = "checkout";
        swi = "!f() { git switch $1 2>/dev/null || git switch -c $1; }; f";
        c = "commit";
        fr = "!git fetch origin \${1:-main} && git rebase -i \${1:-main}";
      };

      core = {
        editor = "nvim";
        untrackedCache = true;
        whitespace = "space-before-tab,trailing-space";
        autocrlf = "input";
      };

      merge.conflictstyle = "diff3";

      rebase = {
        # Always update all children branches of the current one when rebasing.
        updateRefs = true;
      };

      color.ui = "auto";
      diff = {
        renames = "copies";
        colorMoved = "default";
        tool = "hunk";
      };
      difftool = {
        prompt = false;
        hunk.cmd = ''hunk difftool "$LOCAL" "$REMOTE" "$MERGED"'';
      };
      help.autoCorrect = "1";
      log.merge = true;
      push = {
        default = "simple";
        autoSetupRemote = true;
        gpgSign = "if-asked";
      };

      url."ssh://git@github.com/" = {
        insteadOf = "https://github.com/";
      };

      url."ssh://git@gist.github.com/" = {
        insteadOf = "https://gist.github.com/";
      };
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper = {
      enable = true;
    };

    settings = {
      aliases = {
        co = "pr checkout";
        pv = "pr view";
      };
    };
  };

  programs.lazygit = {
    enable = true;
    package = pkgs.lazygit;
    # The diff panel is too narrow for the split layout.
    settings.git.diffRenderers = [ { command = "hunk pager --mode unified"; } ];
  };

  programs.zsh.shellAliases = {
    g = "git";
    gc = "git commit";
    ga = "git add";
    gf = "git pull";
    gp = "git push";
    gpf = "git push --force";
    gs = "git status";
    gco = "git co";
    gswi = "git swi";
    gb = "git branch";
    lg = "lazygit";
  };
}
