{
  config,
  lib,
  ...
}:
{
  programs.zsh = {
    enable = true;

    dotDir = "${config.xdg.configHome}/zsh";
    defaultKeymap = "viins";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      path = "${config.xdg.dataHome}/zsh/history";
      save = 10000;
      ignoreDups = true;
      share = true;
      extended = true;

      # Both belong here rather than in setOptions below: this block maps every
      # option it knows to either FOO or NO_FOO and appends the result after
      # anything set by hand, so a bare "HIST_FIND_NO_DUPS" would be negated by
      # the NO_ form emitted for the default of false.
      findNoDups = true;
      expireDuplicatesFirst = true;
    };

    # Anything home-manager's history block already owns (EXTENDED_HISTORY,
    # HIST_IGNORE_DUPS, SHARE_HISTORY, ...) is set through the options above.
    setOptions = [
      # Directory stack
      "AUTO_PUSHD" # Push directories automatically
      "PUSHD_IGNORE_DUPS" # Don't push duplicates
      "PUSHD_SILENT" # Don't print directory stack

      # Completion
      "COMPLETE_IN_WORD" # Complete from both ends of a word
      "ALWAYS_TO_END" # Move cursor to end after completion
      "PATH_DIRS" # Perform path search even on commands with slashes
      "AUTO_MENU" # Show completion menu on tab press
      "COMPLETE_ALIASES" # Complete aliases

      # History
      "HIST_REDUCE_BLANKS" # Remove superfluous blanks
      "HIST_VERIFY" # Don't execute immediately upon history expansion

      # Job control
      "LONG_LIST_JOBS" # List jobs in long format
      "AUTO_RESUME" # Resume existing jobs instead of creating new ones
      "NOTIFY" # Report status of background jobs immediately

      # Input/Output
      "CORRECT" # Command correction
      "INTERACTIVE_COMMENTS" # Allow comments in interactive shell
      "RC_QUOTES"
      "NO_FLOW_CONTROL" # Disable start/stop characters in shell editor
    ];

    initContent = lib.mkMerge [
      ''
        # Better history search
        autoload -U up-line-or-beginning-search
        autoload -U down-line-or-beginning-search
        zle -N up-line-or-beginning-search
        zle -N down-line-or-beginning-search
        bindkey "^[[A" up-line-or-beginning-search
        bindkey "^[[B" down-line-or-beginning-search

        # viins backspace otherwise stops at the point insert mode began.
        bindkey "^?" backward-delete-char

        # Remove / from WORDCHARS for better path word navigation
        export WORDCHARS=''${WORDCHARS/\//}
      ''

      # Last, because tmux blocks: home-manager emits aliases at order 1100 and
      # syntax highlighting at 1200, so at the default order 1000 the shell you
      # drop back into when tmux exits would be only half configured.
      (lib.mkOrder 1300 ''
        # Run fastfetch on shell start (kitty terminal, before tmux attaches)
        if [[ -n "$KITTY_WINDOW_ID" && -z "$TMUX" ]] && command -v fastfetch &>/dev/null; then
          fastfetch
        fi

        # Each kitty window gets its own tmux session; other terminals attach to main.
        if command -v tmux &>/dev/null && [[ -z "$TMUX" && -z "$NVIM" ]]; then
          if [[ -n "$KITTY_WINDOW_ID" ]]; then
            tmux new-session -A -s "kitty-''${KITTY_WINDOW_ID}"
          else
            tmux attach-session -t main 2>/dev/null || tmux new-session -s main
          fi
        fi
      '')
    ];
  };

  # The single alias list. `home.shellAliases` rather than
  # `programs.zsh.shellAliases`: home-manager feeds the former into the latter,
  # so tool modules elsewhere can contribute to the same set.
  #
  # ls/ll/la/lt/lla come from programs.eza (modules/shared/eza).
  home.shellAliases = {
    # Navigation
    ".." = "cd ..";
    "..." = "cd ../..";
    "...." = "cd ../../..";
    "....." = "cd ../../../..";
    conf = "cd ${config.dotfiles.path} && nvim";

    # Git
    ga = "git add";
    gc = "git commit";
    gco = "git checkout";
    gd = "git diff";
    gp = "git push";
    gpl = "git pull";
    gs = "git status";

    # Vim
    v = "nvim";

    # System
    grep = "rg";
    rm = "rm -i";
    cp = "cp -i";
    mv = "mv -i";
    mkdir = "mkdir -p";

    # Utils
    h = "history";
    j = "jobs -l";
    path = "echo -e \${PATH//:/\\n}";
    ports = "sudo lsof -iTCP -sTCP:LISTEN -n -P";
  };
}
