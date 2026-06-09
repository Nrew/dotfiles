{ config, pkgs, ... }:

{
  catppuccin.tmux.enable = true;
  programs.tmux = {
    enable = true;

    terminal = "tmux-256color";
    mouse = true;
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 50000;
    keyMode = "vi";
    customPaneNavigationAndResize = true;
    prefix = "C-space";

    extraConfig = ''
      # Status bar
      set -g status on
      set -g status-justify left
      set -g status-position top
      set -g status-interval 5
      set -g status-left-length 100
      set -g status-right-length 100

      # Window status separator
      set -g window-status-separator ""

      # Automatically renumber windows when one is closed
      set -g renumber-windows on

      # Split panes, preserving current path
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"

      # Copy mode
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi r send -X rectangle-toggle

      # Reload config
      bind r source-file ${config.xdg.configHome}/tmux/tmux.conf \; display "Config reloaded!"

      # Focus events — lets neovim know when the terminal gains/loses focus
      set -g focus-events on

      # True colour passthrough
      set -sa terminal-overrides ",xterm*:Tc"
    '';

    plugins = with pkgs; [
      {
        plugin = tmuxPlugins.resurrect;
        extraConfig = "set -g @resurrect-strategy-nvim 'session'";
      }
      {
        plugin = tmuxPlugins.continuum;
        extraConfig = "set -g @continuum-restore 'on'";
      }
      tmuxPlugins.yank
      tmuxPlugins.vim-tmux-navigator
    ];
  };
}
