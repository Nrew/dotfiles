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

  inherit (config.theme) palette;

  # Every info module gets its own accent, so the block walks the full 14-colour
  # accent range top to bottom instead of printing one flat colour. Grouped by
  # section: system runs blue->green, environment yellow->red, hardware
  # mauve->lavender. Separators use overlay0, which the style guide reserves for
  # inactive borders.
  rule = {
    type = "separator";
    string = "─────────────────────────────────────────";
    outputColor = fg palette.overlay0;
  };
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
        rule

        # System
        {
          type = "os";
          key = "󰒋 os";
          keyColor = fg palette.blue;
          format = "{2} {9}";
        }
        {
          type = "host";
          key = " host";
          keyColor = fg palette.sapphire;
          format = "{1}";
        }
        {
          type = "kernel";
          key = " kernel";
          keyColor = fg palette.sky;
          format = "{1} {2}";
        }
        {
          type = "uptime";
          key = " uptime";
          keyColor = fg palette.teal;
          format = "{?1}{1}d{?} {?2}{2}h{?} {?3}{3}m{?}";
        }
        {
          type = "packages";
          key = "󰏖 packages";
          keyColor = fg palette.green;
        }
        rule

        # Environment
        {
          type = "shell";
          key = " shell";
          keyColor = fg palette.yellow;
        }
        {
          type = "terminal";
          key = " terminal";
          keyColor = fg palette.peach;
        }
        {
          type = "wm";
          key = "󰖲 wm";
          keyColor = fg palette.maroon;
        }
        {
          type = "display";
          key = "󰍹 display";
          keyColor = fg palette.red;
        }
        rule

        # Hardware
        {
          type = "cpu";
          key = " cpu";
          keyColor = fg palette.mauve;
          format = "{1} ({5})";
        }
        {
          type = "gpu";
          key = "󰢮 gpu";
          keyColor = fg palette.pink;
        }
        {
          type = "memory";
          key = " memory";
          keyColor = fg palette.flamingo;
          format = "{1} / {2} ({3})";
        }
        {
          type = "disk";
          key = " disk";
          keyColor = fg palette.rosewater;
          format = "{1} / {2} ({3})";
        }
        {
          type = "battery";
          key = "󰁹 battery";
          keyColor = fg palette.lavender;
          format = "{4} ({5})";
        }
        rule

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
