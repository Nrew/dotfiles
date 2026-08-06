{ ... }:
{
  # Rebinds tmux's prefix+s from choose-tree; kitty's cmd+s sends that key.
  # Requires programs.fzf.tmux.enableShellIntegration (asserted), set in
  # modules/shared/fzf.
  programs.sesh = {
    enable = true;
    enableAlias = true;
    enableTmuxIntegration = true;
    tmuxKey = "s";
    icons = true;
  };
}
