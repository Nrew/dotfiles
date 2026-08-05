{ pkgs, config, ... }:

{
  programs.kitty = {
    enable = true;

    # ────────────────────────────────────────────────────────────────
    # Font Configuration
    # ────────────────────────────────────────────────────────────────

    font = {
      name = config.theme.font.mono;
      size =
        if pkgs.stdenv.isDarwin then config.theme.font.size.normal else config.theme.font.size.normal - 1;
    };

    # ────────────────────────────────────────────────────────────────
    # Core Settings
    # ────────────────────────────────────────────────────────────────

    settings = {
      cursor_shape = "beam";

      tab_bar_style = "hidden";

      window_padding_width = toString config.theme.gap;
      window_border_width = "1pt";

      background_opacity = toString config.theme.opacity.terminal;

      # Smooth animations for clean minimal aesthetics
      repaint_delay = "10";
      input_delay = "3";
      sync_to_monitor = "yes";

      shell_integration = "enabled";
      allow_remote_control = "yes";
      listen_on = "unix:/tmp/kitty-{kitty_pid}";
      enable_audio_bell = "no";

      macos_option_as_alt = "yes";
      macos_quit_when_last_window_closed = "yes";
      macos_show_window_title_in = "none";
      macos_titlebar_color = "background";
    };

    # ────────────────────────────────────────────────────────────────
    # Keybindings
    # ────────────────────────────────────────────────────────────────

    # ────────────────────────────────────────────────────────────────
    # Keybindings
    #
    # A tmux session is always running inside kitty (see the zsh module), so
    # tmux — not kitty — owns the panes, tabs and scrollback. Anything that
    # acted on kitty's own windows was therefore dead: close_window shut the
    # whole OS window instead of the pane, next_window/previous_window and
    # move_window_* addressed kitty splits that never get created, and
    # clear_terminal wiped kitty's buffer rather than the one tmux is drawing.
    #
    # These now send the tmux prefix (C-space = \x00) followed by the key, so
    # the cmd shortcuts do the macOS-obvious thing to the tmux object. `all`
    # rather than `normal` so they still fire when a full-screen program such
    # as neovim has switched the keyboard into a different mode.
    #
    # Pane navigation is deliberately absent: ctrl+h/j/k/l already moves
    # between tmux panes and neovim splits alike, via vim-tmux-navigator.
    # ────────────────────────────────────────────────────────────────

    keybindings = {
      # Panes
      "cmd+d" = "send_text all \\x00|"; # split right
      "cmd+shift+d" = "send_text all \\x00-"; # split down
      "cmd+w" = "send_text all \\x00x"; # close pane (asks first)
      "cmd+enter" = "send_text all \\x00z"; # zoom pane toggle

      # Tabs (tmux windows)
      "cmd+t" = "send_text all \\x00c"; # new
      "cmd+]" = "send_text all \\x00n"; # next
      "cmd+[" = "send_text all \\x00p"; # previous
      "cmd+1" = "send_text all \\x001";
      "cmd+2" = "send_text all \\x002";
      "cmd+3" = "send_text all \\x003";
      "cmd+4" = "send_text all \\x004";
      "cmd+5" = "send_text all \\x005";
      "cmd+6" = "send_text all \\x006";
      "cmd+7" = "send_text all \\x007";
      "cmd+8" = "send_text all \\x008";
      "cmd+9" = "send_text all \\x009";

      # Sessions, search, scrollback
      "cmd+s" = "send_text all \\x00s"; # session picker
      "cmd+f" = "send_text all \\x00/"; # copy mode, search backwards
      "cmd+k" = "send_text all \\x00\\x0b"; # clear screen + history

      # Kitty itself
      "cmd+n" = "new_os_window"; # new window = new tmux session
      "cmd+plus" = "change_font_size all +2.0";
      "cmd+minus" = "change_font_size all -2.0";
      "cmd+0" = "change_font_size all 0";
      "cmd+c" = "copy_to_clipboard";
      "cmd+v" = "paste_from_clipboard";
      "cmd+shift+r" = "load_config_file";
    };
  };
}
