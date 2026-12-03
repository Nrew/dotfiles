{ lib, pkgs, ... }:
{
  programs.zsh.initContent = lib.mkMerge [
    # After compinit (570) and before anything else wraps the completion
    # widgets; programs.zsh.plugins would source it too late (900).
    (lib.mkOrder 580 ''
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh

      zstyle ':completion:*' menu no
      zstyle ':completion:*:descriptions' format '[%d]'
      zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
      zstyle ':fzf-tab:*' switch-group '<' '>'
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath'
    '')

    # After vivid exports LS_COLORS (1000).
    (lib.mkOrder 1050 ''
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
    '')
  ];
}
