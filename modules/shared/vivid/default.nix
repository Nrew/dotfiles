{ ... }:
{
  # Generates LS_COLORS from a real theme rather than the eight-colour default.
  # eza has its own catppuccin theme and ignores LS_COLORS, so this is for
  # everything else that reads it: zsh's completion menu, fzf previews, tree,
  # and any tool falling back to coreutils ls.
  #
  # catppuccin.vivid (auto-enabled) sets activeTheme to the active flavor, so
  # nothing needs naming here.
  programs.vivid = {
    enable = true;
    enableZshIntegration = true;
  };
}
