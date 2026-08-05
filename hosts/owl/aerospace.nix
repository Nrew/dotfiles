{
  config,
  lib,
  user,
  ...
}:

let
  # Borders wants 0xAARRGGBB (opaque); the palette stores "#rrggbb". Read from
  # the home-manager theme so the outline still follows catppuccin.accent —
  # same source of truth as before, just no longer via a TOML placeholder.
  theme = config.home-manager.users.${user}.theme;
  toBorderColor = hex: "0xff${lib.removePrefix "#" hex}";
in
{
  # ────────────────────────────────────────────────────────────────
  # AeroSpace
  #
  # nix-darwin runs the package under a launchd agent with KeepAlive, which is
  # why start-at-login and after-login-command are absent: the module asserts
  # they are unset, because launchd owns startup instead.
  #
  # Window rules use the `if.app-id` table form rather than the newer
  # `if = 'test %{app-bundle-id} = ...'` string, because the module's
  # on-window-detected option is typed and only accepts the table. Upstream
  # calls `if.*` soft deprecated but says it "will probably remain supported
  # forever given its wide use", and config-version 2 does not reject it.
  # ────────────────────────────────────────────────────────────────

  services.aerospace = {
    enable = true;

    settings = {
      config-version = 2;

      # Required under config-version 2: v1 inferred these from the workspace
      # names in [mode.*.binding]. v2 defaults to empty, which would let empty
      # workspaces vanish and break `workspace next/prev` cycling.
      persistent-workspaces = [
        "1"
        "2"
        "3"
        "4"
        "5"
        "6"
        "7"
        "8"
        "9"
      ];

      # Hyprland-like tiling: flatten containers, and alternate orientation for
      # nested ones so new splits spiral.
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;

      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";
      accordion-padding = 30;
      key-mapping.preset = "qwerty";

      on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
      on-focus-changed = [ "move-mouse window-lazy-center" ];

      gaps = {
        inner.horizontal = 12;
        inner.vertical = 12;
        outer.left = 12;
        outer.right = 12;
        outer.top = 12;
        outer.bottom = 12;
      };

      mode.main.binding = {
        # Workspaces
        alt-1 = "workspace 1";
        alt-2 = "workspace 2";
        alt-3 = "workspace 3";
        alt-4 = "workspace 4";
        alt-5 = "workspace 5";
        alt-6 = "workspace 6";
        alt-7 = "workspace 7";
        alt-8 = "workspace 8";
        alt-9 = "workspace 9";

        alt-shift-1 = "move-node-to-workspace 1";
        alt-shift-2 = "move-node-to-workspace 2";
        alt-shift-3 = "move-node-to-workspace 3";
        alt-shift-4 = "move-node-to-workspace 4";
        alt-shift-5 = "move-node-to-workspace 5";
        alt-shift-6 = "move-node-to-workspace 6";
        alt-shift-7 = "move-node-to-workspace 7";
        alt-shift-8 = "move-node-to-workspace 8";
        alt-shift-9 = "move-node-to-workspace 9";

        # Focus and move, vim-style
        alt-h = "focus left";
        alt-j = "focus down";
        alt-k = "focus up";
        alt-l = "focus right";

        alt-shift-h = "move left";
        alt-shift-j = "move down";
        alt-shift-k = "move up";
        alt-shift-l = "move right";

        # Layout
        alt-f = "layout floating tiling";
        alt-t = "layout tiles";
        alt-s = "layout accordion";
        alt-m = "fullscreen";
        alt-r = "mode resize";

        alt-enter = "exec-and-forget open -na Kitty";
      };

      mode.resize.binding = {
        esc = "mode main";
        enter = "mode main";
        h = "resize width -50";
        l = "resize width +50";
        k = "resize height -50";
        j = "resize height +50";
        b = "balance-sizes";
        minus = "resize smart -50";
        equal = "resize smart +50";
      };

      # Apps land in the workspace that matches what they are for. Related apps
      # share one (browsers on 2, Discord + Mail on 5); 7-9 stay free for
      # scratch work.
      #
      #   1 kitty  2 Zen/Safari  3 VS Code  4 Obsidian  5 Discord/Mail  6 Spotify
      #
      # No floating rules on purpose: AeroSpace already floats windows with no
      # fullscreen button via its dialog heuristic, so System Settings and
      # similar panels are unmanaged without being told.
      on-window-detected = [
        {
          "if".app-id = "net.kovidgoyal.kitty";
          run = "move-node-to-workspace 1";
        }
        {
          "if".app-id = "app.zen-browser.zen";
          run = "move-node-to-workspace 2";
        }
        {
          "if".app-id = "com.apple.Safari";
          run = "move-node-to-workspace 2";
        }
        {
          "if".app-id = "com.microsoft.VSCode";
          run = "move-node-to-workspace 3";
        }
        {
          "if".app-id = "md.obsidian";
          run = "move-node-to-workspace 4";
        }
        {
          "if".app-id = "com.hnc.Discord";
          run = "move-node-to-workspace 5";
        }
        {
          "if".app-id = "com.apple.mail";
          run = "move-node-to-workspace 5";
        }
        {
          "if".app-id = "com.spotify.client";
          run = "move-node-to-workspace 6";
        }
      ];
    };
  };

  # ────────────────────────────────────────────────────────────────
  # JankyBorders
  #
  # Outlines the focused window. Previously a brew formula launched from
  # aerospace's after-startup-command; now its own launchd agent, so it no
  # longer depends on AeroSpace having started successfully.
  # ────────────────────────────────────────────────────────────────

  services.jankyborders = {
    enable = true;
    width = 5.0;
    hidpi = true;
    active_color = toBorderColor theme.accentHex;
    inactive_color = toBorderColor theme.palette.surface1;
  };
}
