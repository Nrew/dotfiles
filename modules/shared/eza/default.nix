{ ... }:
{
  programs.eza = {
    enable = true;
    enableZshIntegration = true;

    icons = "auto";
    git = true;

    # Folded into the `eza` alias the module generates, so the ls/ll/la aliases
    # inherit them. `theme` is deliberately unset: catppuccin.eza already owns
    # xdg.configFile."eza/theme.yml" and the two would collide.
    extraOptions = [
      "--group-directories-first"
      "--hyperlink"
    ];
  };
}
