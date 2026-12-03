{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Shown before a window's name, keyed by an fnmatch pattern for the program
  # running in it.
  programIcons = [
    {
      pattern = "claude";
      icon = "";
    }
    {
      pattern = "*vim";
      icon = "";
    }
    {
      pattern = "*sh";
      icon = "";
    }
  ];
  windowIcon = lib.foldr (
    p: rest: "#{?#{m:${p.pattern},#{pane_current_command}},${p.icon} ,${rest}}"
  ) "" programIcons;
in
{
  # Read when the catppuccin plugin loads, so it has to go in the plugin's own
  # extraConfig — home-manager emits that immediately before the plugin's
  # run-shell. The status-* wiring below is the opposite case.
  catppuccin.tmux.extraConfig = ''
    set -g @catppuccin_window_status_style "rounded"
    set -g @catppuccin_window_number_position "right"
    set -g @catppuccin_window_text " ${windowIcon}#W"
    set -g @catppuccin_window_current_text " ${windowIcon}#W"
    set -g @catppuccin_session_icon " "
    set -g @catppuccin_date_time_icon "󰅐 "
    set -g @catppuccin_date_time_text " %H:%M"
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
    focusEvents = true; # so neovim knows when the terminal gains/loses focus
    prefix = "C-space";

    extraConfig = ''
      # Status bar
      set -g status-justify left
      set -g status-position top
      set -g status-interval 5
      set -g status-left-length 100
      set -g status-right-length 100

      # Window status separator
      set -g window-status-separator ""

      # Automatically renumber windows when one is closed
      set -g renumber-windows on

      # Lets kitty's graphics protocol through, for fastfetch's logo.
      set -g allow-passthrough on

      # Split panes, preserving current path
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"

      # Copy mode
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi r send -X rectangle-toggle

      # Targets for the cmd-key bindings in modules/shared/kitty. Both keys are
      # free: h/j/k/l and H/J/K/L are taken by customPaneNavigationAndResize.
      # C-k clears the visible screen *and* the scrollback, which is what cmd+k
      # is expected to do — clear_terminal in kitty would only clear kitty's own
      # buffer, not the one tmux is drawing into.
      bind C-k send-keys -R \; clear-history \; display "Screen and history cleared"
      bind / copy-mode \; send-keys ?

      # Reload config
      bind r source-file ${config.xdg.configHome}/tmux/tmux.conf \; display "Config reloaded!"

      # True colour passthrough
      set -sa terminal-overrides ",xterm*:Tc"
    '';

    # Order matters throughout. home-manager emits a plugin's extraConfig
    # immediately before that plugin's run-shell, which is the only hook for
    # interleaving configuration between plugins.
    #
    # mkAfter places this list after the plugin the catppuccin module
    # contributes, so @catppuccin_status_* is defined before it is referenced.
    plugins = lib.mkAfter (
      with pkgs;
      [
        {
          plugin = tmuxPlugins.resurrect;
          extraConfig = "set -g @resurrect-strategy-nvim 'session'";
        }
        tmuxPlugins.yank
        tmuxPlugins.vim-tmux-navigator

        # The status bar must be assembled here, before cpu and battery load:
        # both scan status-right for their own placeholders
        # (#{cpu_percentage}, #{battery_icon}, ...) and rewrite it when their
        # script runs. Setting status-right from extraConfig instead would land
        # after every run-shell, leaving the placeholders unsubstituted and
        # both segments blank.
        #
        # Windows occupy the left (status-justify left), so status-left is empty.
        {
          plugin = tmuxPlugins.cpu;
          extraConfig = ''
            set -g status-left ""
            set -g  status-right "#{E:@catppuccin_status_session}"
            set -agF status-right "#{E:@catppuccin_status_cpu}"
            set -agF status-right "#{E:@catppuccin_status_battery}"
            set -ag status-right "#{E:@catppuccin_status_date_time}"
          '';
        }
        tmuxPlugins.battery

        # Last: continuum appends its own #(continuum_save.sh) poller to
        # status-right when it loads, and any later assignment would drop it,
        # silently disabling autosave while restore kept reading a stale
        # snapshot. Also depends on resurrect, loaded above.
        {
          plugin = tmuxPlugins.continuum;
          extraConfig = "set -g @continuum-restore 'on'";
        }
      ]
    );
  };
}
