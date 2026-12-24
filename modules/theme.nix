{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # Rosé Pine's main (dark) palette, shared by tools without an upstream port.
  colors = {
    base = "#191724";
    surface = "#1f1d2e";
    overlay = "#26233a";
    muted = "#6e6a86";
    subtle = "#908caa";
    text = "#e0def4";
    love = "#eb6f92";
    gold = "#f6c177";
    rose = "#ebbcba";
    pine = "#31748f";
    foam = "#9ccfd8";
    iris = "#c4a7e7";
    highlightMed = "#403d52";
    highlightHigh = "#524f67";
  };
  # Line and word backgrounds from Rosé Pine's Delta theme.
  diff = {
    added = "#1b202f";
    addedWord = "#25465a";
    removed = "#2e202f";
    removedWord = "#82435b";
  };
  # Codex can't run a status line command, so agy and Claude Code render its built-in items
  # (model-with-reasoning, context-used) the way Codex colors them from the Rosé Pine syntax theme.
  agentStatusLine =
    let
      foreground =
        hex:
        let
          channel = i: toString (lib.fromHexString (builtins.substring i 2 hex));
        in
        ''\u001b[38;2;${channel 1};${channel 3};${channel 5}m'';
    in
    pkgs.writeShellScript "agent-statusline" ''
      exec ${lib.getExe pkgs.jq} -r '
        (if .effort.level then " \(.effort.level)" else "" end) as $effort
        | [
            (.model.display_name // empty | "${foreground colors.pine}\(.)\($effort)"),
            (.cycle_mode // empty | "${foreground colors.foam}\(.)"),
            (.context_window.used_percentage // empty | "${foreground colors.gold}Context \(round)% used")
          ]
        | join("${foreground colors.muted} · ") + "\u001b[0m"
      '
    '';
  tmTheme = {
    src = inputs.rose-pine-tm-theme;
    file = "dist/rose-pine.tmTheme";
  };
  starshipTheme = builtins.fromTOML (builtins.readFile "${inputs.rose-pine-starship}/rose-pine.toml");
  lazygitConfigDir =
    if pkgs.stdenv.hostPlatform.isDarwin && !config.xdg.enable then
      "${config.home.homeDirectory}/Library/Application Support"
    else
      config.xdg.configHome;
in
{
  programs.antigravity-cli.settings = {
    colorScheme = "rose-pine";
    statusLine = {
      enabled = true;
      type = "command";
      command = "${agentStatusLine}";
    };
  };
  # Roles mirror the Claude Code theme below; syntax tokens follow the Rosé Pine tmTheme Codex uses.
  home.file.".gemini/antigravity-cli/themes/rose-pine.json".text = builtins.toJSON {
    base = "terminal";
    light = false;
    colors = {
      fg = colors.text;
      accent = colors.rose;
      border = colors.iris;
      userFg = colors.iris;
      agentFg = colors.foam;
      addFg = colors.foam;
      addBg = diff.added;
      addWordBg = diff.addedWord;
      removeFg = colors.love;
      removeBg = diff.removed;
      removeWordBg = diff.removedWord;
      lineNumFg = colors.muted;
      toolFg = colors.gold;
      taskFg = colors.iris;
      errorFg = colors.love;
      warningFg = colors.gold;
      linkFg = colors.foam;
      mutedFg = colors.subtle;
      dimFg = colors.muted;
      hoverBg = colors.overlay;
      searchBg = colors.highlightMed;
      searchActiveBg = colors.highlightHigh;
    };
    code = {
      keyword = colors.pine;
      string = colors.gold;
      comment = colors.subtle;
      number = colors.gold;
      type = colors.foam;
      func = colors.rose;
      atom = colors.gold;
      variable = colors.text;
      builtin = colors.rose;
      operator = colors.subtle;
      meta = colors.iris;
      property = colors.iris;
      tag = colors.pine;
    };
  };

  programs.atuin.settings.theme.name = "rose-pine";
  home.file.".config/atuin/themes/rose-pine.toml".source =
    "${inputs.rose-pine-atuin}/dist/rose-pine.toml";

  programs.bat = {
    config.theme = "rose-pine";
    themes.rose-pine = tmTheme;
  };

  programs.btop.settings.color_theme = "rose-pine";
  home.file.".config/btop/themes/rose-pine.theme".source = "${inputs.rose-pine-btop}/rose-pine.theme";

  programs.claude-code.settings = {
    theme = "custom:rose-pine";
    statusLine = {
      type = "command";
      command = "${agentStatusLine}";
    };
  };
  home.file."${config.programs.claude-code.configDir}/themes/rose-pine.json".text = builtins.toJSON {
    name = "Rosé Pine";
    base = "dark";
    overrides = {
      inherit (colors) text;
      inverseText = colors.base;
      claude = colors.rose;
      claudeShimmer = colors.text;
      inactive = colors.subtle;
      inactiveShimmer = colors.text;
      subtle = colors.muted;
      promptBorder = colors.iris;
      promptBorderShimmer = colors.text;
      suggestion = colors.foam;
      permission = colors.gold;
      permissionShimmer = colors.text;
      remember = colors.iris;
      success = colors.foam;
      error = colors.love;
      warning = colors.gold;
      warningShimmer = colors.text;
      merged = colors.iris;
      planMode = colors.foam;
      autoAccept = colors.iris;
      bashBorder = colors.gold;
      fastMode = colors.gold;
      fastModeShimmer = colors.text;
      ide = colors.foam;
      userMessageBackground = colors.surface;
      userMessageBackgroundHover = colors.overlay;
      bashMessageBackgroundColor = colors.overlay;
      memoryBackgroundColor = colors.surface;
      composerSidebarBackground = colors.surface;
      selectionBg = colors.highlightMed;
      diffAdded = diff.added;
      diffAddedWord = diff.addedWord;
      diffRemoved = diff.removed;
      diffRemovedWord = diff.removedWord;
    };
  };

  programs.codex.settings.tui = {
    theme = "rose-pine";
    status_line = [
      "model-with-reasoning"
      "context-used"
    ];
  };
  home.file.".codex/themes/rose-pine.tmTheme".source = "${tmTheme.src}/${tmTheme.file}";

  # Hunk's own rose-pine blends its surfaces and diff backgrounds instead of using the palette.
  programs.hunk.settings = {
    theme = "rose-pine-main";
    themes.rose-pine-main = {
      base = "rose-pine";
      label = "Rosé Pine";
      panel = colors.surface;
      panelAlt = colors.surface;
      border = colors.highlightMed;
      accentMuted = colors.highlightMed;
      selectedHunk = colors.highlightMed;
      muted = colors.subtle;
      badgeNeutral = colors.subtle;
      lineNumberFg = colors.muted;
      noteBackground = colors.surface;
      noteTitleBackground = colors.surface;
      addedBg = diff.added;
      addedContentBg = diff.addedWord;
      removedBg = diff.removed;
      removedContentBg = diff.removedWord;
      movedAddedBg = colors.overlay;
      movedRemovedBg = colors.overlay;
      # Match the tmTheme bat and Codex use where hunk's syntax colors differ.
      syntax_scopes = {
        comment = colors.subtle;
        "constant.numeric" = colors.gold;
        "constant.language" = colors.gold;
        "entity.name.tag" = colors.pine;
        "support.function" = colors.rose;
      };
    };
  };

  # Ensure Home Manager creates the base file even when there are no other
  # LazyGit settings, then merge the upstream theme after it.
  programs.lazygit.settings.gui = { };
  home.sessionVariables.LG_CONFIG_FILE = "${lazygitConfigDir}/lazygit/config.yml,${inputs.rose-pine-lazygit}/themes/rose-pine.yml";

  programs.starship.settings = starshipTheme // {
    # Keep the existing context indicators alongside the upstream prompt layout.
    format =
      builtins.replaceStrings
        [ "$username" "$git_status" ]
        [
          "$username$hostname"
          "$git_status$git_state$cmd_duration"
        ]
        starshipTheme.format;
    right_format = "$kubernetes";
    kubernetes = {
      format = "[$context:$namespace]($style)";
      style = "foam";
      disabled = false;
    };
  };

  programs.zsh.syntaxHighlighting.styles = {
    command = "fg=${colors.foam}";
    builtin = "fg=${colors.foam}";
    alias = "fg=${colors.foam}";
    function = "fg=${colors.foam}";
    unknown-token = "fg=${colors.love}";
    reserved-word = "fg=${colors.iris}";
    single-quoted-argument = "fg=${colors.gold}";
    double-quoted-argument = "fg=${colors.gold}";
    comment = "fg=${colors.muted}";
    path = "fg=${colors.text},underline";
  };
}
