{ ... }:
let
  # --follow to traverse symlinked project dirs, and .git excluded rather than
  # left to fd's gitignore handling, which --hidden would otherwise expose.
  fd = type: "fd --type ${type} --hidden --follow --exclude .git";
in
{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;

    defaultCommand = fd "f";
    fileWidget.command = fd "f";
    changeDirWidget.command = fd "d";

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

    # Required by an assertion in programs.sesh (modules/shared/sesh), and set
    # here because it affects every fzf widget, not just sesh's picker.
    #
    # It exports FZF_TMUX=1, which fzf's __fzfcmd turns into `fzf-tmux`. On its
    # own that means `-d40%` — a bottom split pane — so the options below ask
    # for a centred popup instead, matching the one sesh's own picker opens.
    # The whole thing is guarded on $TMUX_PANE upstream, so widgets outside
    # tmux are unaffected.
    tmux = {
      enableShellIntegration = true;
      shellIntegrationOptions = [ "-p 80%,70%" ];
    };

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
