{
  config,
  lib,
  user,
  ...
}:

let
  # Read from the home-manager theme so gaps follow theme.gap and the border
  # follows catppuccin.accent.
  theme = config.home-manager.users.${user}.theme;

  # Borders wants 0xAARRGGBB (opaque); the palette stores "#rrggbb".
  toBorderColor = hex: "0xff${lib.removePrefix "#" hex}";

  workspaces = map toString (lib.range 1 9);

  # Apps land in the workspace that matches what they are for. Related apps
  # share one (browsers on 2, Discord + Mail on 5); 7-9 stay free for scratch
  # work.
  appWorkspaces = {
    "net.kovidgoyal.kitty" = 1;
    "app.zen-browser.zen" = 2;
    "com.apple.Safari" = 2;
    "com.microsoft.VSCode" = 3;
    "md.obsidian" = 4;
    "com.hnc.Discord" = 5;
    "com.apple.mail" = 5;
    "com.spotify.client" = 6;
  };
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
      persistent-workspaces = workspaces;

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
        inner = lib.genAttrs [ "horizontal" "vertical" ] (_: theme.gap);
        outer = lib.genAttrs [ "left" "right" "top" "bottom" ] (_: theme.gap);
      };

      mode.main.binding =
        # Workspaces: alt-N to switch, alt-shift-N to send the window there.
        lib.listToAttrs (
          lib.concatMap (n: [
            (lib.nameValuePair "alt-${n}" "workspace ${n}")
            (lib.nameValuePair "alt-shift-${n}" "move-node-to-workspace ${n}")
          ]) workspaces
        )
        // {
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

      # No floating rules on purpose: AeroSpace already floats windows with no
      # fullscreen button via its dialog heuristic, so System Settings and
      # similar panels are unmanaged without being told.
      on-window-detected = lib.mapAttrsToList (appId: workspace: {
        "if".app-id = appId;
        run = "move-node-to-workspace ${toString workspace}";
      }) appWorkspaces;
    };
  };

  # ────────────────────────────────────────────────────────────────
  # JankyBorders
  #
  # Outlines the focused window. Its own launchd agent rather than an
  # after-startup-command, so it does not depend on AeroSpace starting.
  # ────────────────────────────────────────────────────────────────

  services.jankyborders = {
    enable = true;
    width = 5.0;
    hidpi = true;
    active_color = toBorderColor theme.accentHex;
    inactive_color = toBorderColor theme.palette.surface1;
  };
}
