{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Read when the catppuccin plugin loads, so it has to go in the plugin's own
  # extraConfig — home-manager emits that immediately before the plugin's
  # run-shell. The status-* wiring below is the opposite case.
  catppuccin.tmux.extraConfig = ''
    set -g @catppuccin_window_status_style "rounded"
    set -g @catppuccin_window_number_position "right"
    set -g @catppuccin_window_text " #W"
    set -g @catppuccin_window_current_text " #W"
    set -g @catppuccin_date_time_text "%H:%M"
  '';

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

      # Focus events so neovim knows when the terminal gains/loses focus
      set -g focus-events on

      # True colour passthrough
      set -sa terminal-overrides ",xterm*:Tc"

      # Catppuccin status modules. home-manager emits extraConfig with mkAfter,
      # i.e. after every plugin has been sourced, which is what these need —
      # #{E:@catppuccin_status_*} is only defined once the plugin has run.
      # Windows occupy the left (status-justify left), so status-left is empty.
      set -g status-left ""
      set -g  status-right "#{E:@catppuccin_status_application}"
      set -ag status-right "#{E:@catppuccin_status_session}"
      set -agF status-right "#{E:@catppuccin_status_cpu}"
      set -agF status-right "#{E:@catppuccin_status_battery}"
      set -ag status-right "#{E:@catppuccin_status_date_time}"
    '';

    # mkAfter so these are sourced after the plugin the catppuccin module
    # contributes: the cpu and battery status modules are backed by
    # tmuxPlugins.cpu / tmuxPlugins.battery and only resolve once those have
    # run. Without it the merge order of the two definitions is incidental.
    plugins = lib.mkAfter (
      with pkgs;
      [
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
        tmuxPlugins.cpu
        tmuxPlugins.battery
      ]
    );
  };
}
