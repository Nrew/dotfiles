{
  config,
  lib,
  pkgs,
  self,
  ...
}:
let
  # fastfetch has no catppuccin port and takes raw SGR sequences, so palette
  # colors are converted to 24-bit foreground escapes here rather than being
  # hardcoded. Tracks `theme.catppuccin.flavor` via `theme.palette`.
  fg =
    hex:
    let
      h = lib.removePrefix "#" hex;
      channel = offset: toString (lib.fromHexString (builtins.substring offset 2 h));
    in
    "38;2;${channel 0};${channel 2};${channel 4}";
in
{
  xdg.configFile."fastfetch/logo/tvchany.png".source = "${self}/images/tvchany.png";

  programs.fastfetch = {
    enable = true;

    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";

      logo = {
        type = "kitty-icat";
        source = "${config.xdg.configHome}/fastfetch/logo/tvchany.png";
        padding.top = 1;
      };

      display = {
        separator = "  ";
        key.width = 24;
        color = {
          keys = fg config.theme.palette.subtext0;
          output = fg config.theme.palette.text;
        };
      };

      modules = [
        {
          type = "title";
          format = "[ {1}@{2} ]";
          color = {
            user = fg config.theme.accentHex;
            at = fg config.theme.palette.overlay1;
            host = fg config.theme.accentHex;
          };
        }
        {
          type = "separator";
          string = "─────────────────────────────────────────";
        }

        # System
        {
          type = "os";
          key = "󰒋 os";
          format = "{2} {9}";
        }
        {
          type = "host";
          key = " host";
          format = "{1}";
        }
        {
          type = "kernel";
          key = " kernel";
          format = "{1} {2}";
        }
        {
          type = "uptime";
          key = " uptime";
          format = "{?1}{1}d{?} {?2}{2}h{?} {?3}{3}m{?}";
        }
        {
          type = "packages";
          key = "󰏖 packages";
        }
        {
          type = "separator";
          string = "─────────────────────────────────────────";
        }

        # Environment
        {
          type = "shell";
          key = " shell";
        }
        {
          type = "terminal";
          key = " terminal";
        }
        {
          type = "wm";
          key = "󰖲 wm";
        }
        {
          type = "display";
          key = "󰍹 display";
        }
        {
          type = "separator";
          string = "─────────────────────────────────────────";
        }

        # Hardware
        {
          type = "cpu";
          key = " cpu";
          format = "{1} ({5})";
        }
        {
          type = "gpu";
          key = "󰢮 gpu";
        }
        {
          type = "memory";
          key = " memory";
          format = "{1} / {2} ({3})";
        }
        {
          type = "disk";
          key = " disk";
          folders = "/";
          format = "{1} / {2} ({3})";
        }
        {
          type = "battery";
          key = "󰁹 battery";
          format = "{4} ({5})";
        }
        {
          type = "separator";
          string = "─────────────────────────────────────────";
        }

        { type = "break"; }
        {
          type = "colors";
          paddingLeft = 2;
          block = {
            width = 2;
            height = 1;
          };
        }
        {
          type = "separator";
          string = "栄光を人類に";
        }
      ];
    };
  };
}
