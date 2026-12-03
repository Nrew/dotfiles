{
  pkgs,
  config,
  lib,
  ...
}:

let
  # The tmux prefix (C-space = \x00) followed by a key.
  tmux = key: "send_text all \\x00${key}";
in
{
  programs.kitty = {
    enable = true;

    # ────────────────────────────────────────────────────────────────
    # Font Configuration
    # ────────────────────────────────────────────────────────────────

    font = {
      name = config.theme.font.mono;
      size =
        if pkgs.stdenv.hostPlatform.isDarwin then config.theme.font.size else config.theme.font.size - 1;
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

      # "yes" would also obey escape codes in any output, ssh sessions included.
      allow_remote_control = "socket-only";
      listen_on = "unix:/tmp/kitty-{kitty_pid}";
      enable_audio_bell = "no";

      macos_option_as_alt = "yes";
      macos_quit_when_last_window_closed = "yes";
      macos_show_window_title_in = "none";
      macos_titlebar_color = "background";
    };

    # ────────────────────────────────────────────────────────────────
    # Keybindings
    #
    # A tmux session always runs inside kitty (see the zsh module), so tmux
    # owns the panes, tabs and scrollback.
    #
    # Mode is `all`, not `normal`, so they still fire when a full-screen
    # program such as neovim has switched the keyboard into another mode.
    #
    # No pane navigation here on purpose: ctrl+h/j/k/l already crosses tmux
    # panes and neovim splits alike, via vim-tmux-navigator.
    # ────────────────────────────────────────────────────────────────

    keybindings = {
      # Panes
      "cmd+d" = tmux "|"; # split right
      "cmd+shift+d" = tmux "-"; # split down
      "cmd+w" = tmux "x"; # close pane (asks first)
      "cmd+enter" = tmux "z"; # zoom pane toggle

      # Tabs (tmux windows)
      "cmd+t" = tmux "c"; # new
      "cmd+]" = tmux "n"; # next
      "cmd+[" = tmux "p"; # previous

      # Sessions, search, scrollback
      "cmd+s" = tmux "s"; # session picker
      "cmd+f" = tmux "/"; # copy mode, search backwards
      "cmd+k" = tmux "\\x0b"; # clear screen + history

      # Kitty itself
      "cmd+n" = "new_os_window"; # new window = new tmux session
      "cmd+plus" = "change_font_size all +2.0";
      "cmd+minus" = "change_font_size all -2.0";
      "cmd+0" = "change_font_size all 0";
      "cmd+c" = "copy_to_clipboard";
      "cmd+v" = "paste_from_clipboard";
      "cmd+shift+r" = "load_config_file";
    }
    # cmd+N selects tmux window N.
    // lib.listToAttrs (map (n: lib.nameValuePair "cmd+${n}" (tmux n)) (map toString (lib.range 1 9)));
  };
}
