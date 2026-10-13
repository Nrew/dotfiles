{ ... }:
{
  # Frecency-ranked `cd`. The zsh integration also defines `zi`, an
  # interactive jump that reuses the fzf configured in modules/shared/fzf.
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
