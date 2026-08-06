{ ... }:
{
  # Not redundant with eza, which has its own theme and ignores LS_COLORS.
  # This covers zsh completion, fzf previews, tree and coreutils ls.
  programs.vivid = {
    enable = true;
    enableZshIntegration = true;
  };
}
