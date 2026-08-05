{ ... }:
{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;

    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    fileWidget.command = "fd --type f --hidden --follow --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";

    # Widget-specific previews. The ctrl-/ toggle below only does something
    # once a preview command exists.
    fileWidget.options = [
      "--preview 'bat --style=numbers --color=always --line-range=:200 {}'"
      "--preview-window=right:60%:border-rounded"
    ];
    changeDirWidget.options = [
      "--preview 'eza --tree --level=2 --icons --colour=always {}'"
      "--preview-window=right:60%:border-rounded"
    ];
    # Atuin owns ctrl-r (modules/shared/atuin). Its zsh integration is sourced
    # after fzf's and would shadow this binding anyway; disabling it here makes
    # that explicit instead of order-dependent.
    historyWidget.command = "";

    defaultOptions = [
      "--height=40%"
      "--layout=reverse"
      "--border=rounded"
      "--margin=1"
      "--padding=1"
      "--info=inline"
      "--prompt='❯ '"
      "--pointer='▶'"
      "--marker='✓'"
      "--ansi"
      "--bind='ctrl-/:toggle-preview'"
      "--bind='ctrl-u:preview-page-up'"
      "--bind='ctrl-d:preview-page-down'"
    ];
  };
}
