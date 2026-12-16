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
  };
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
  # agy inherits the terminal palette; only the status line accepts custom colors.
  programs.antigravity-cli.settings = {
    colorScheme = "terminal";
    statusLine = {
      enabled = true;
      type = "command";
      command =
        let
          foreground =
            hex:
            let
              channel = i: toString (lib.fromHexString (builtins.substring i 2 hex));
            in
            ''\u001b[38;2;${channel 1};${channel 3};${channel 5}m'';
        in
        pkgs.writeShellScript "agy-statusline" ''
          exec ${lib.getExe pkgs.jq} -r '
            [
              "${foreground colors.iris}\(.model.display_name // "Antigravity")",
              (.cycle_mode // empty | "${foreground colors.rose}\(.)"),
              (.context_window.used_percentage // empty | "${foreground colors.foam}\(round)% context")
            ] | join("  ") + "\u001b[0m"
          '
        '';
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

  programs.claude-code.settings.theme = "custom:rose-pine";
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
      selectionBg = "#403d52";
      # Match the line and word backgrounds from Rosé Pine's Delta theme.
      diffAdded = "#1b202f";
      diffAddedWord = "#25465a";
      diffRemoved = "#2e202f";
      diffRemovedWord = "#82435b";
    };
  };

  programs.codex.settings.tui.theme = "rose-pine";
  home.file.".codex/themes/rose-pine.tmTheme".source = "${tmTheme.src}/${tmTheme.file}";

  programs.delta.options = {
    features = "rose-pine";
    syntax-theme = "rose-pine";
  };
  programs.git.includes = [ { path = "${inputs.rose-pine-delta}/dist/rose-pine.gitconfig"; } ];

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
