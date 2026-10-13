{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.theme;

  # The catppuccin flake publishes its palette as JSON. Reading it here is what
  # lets modules with no catppuccin port of their own (aerospace/JankyBorders,
  # spicetify, fastfetch) follow `theme.flavor` instead of carrying hardcoded
  # hex that silently drifts when the flavor changes.
  palette = builtins.fromJSON (
    builtins.readFile "${
      inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.palette
    }/palette.json"
  );
in
{
  # Options only: everything here is read by other modules, so there is nothing
  # to gate behind an `enable`.
  options.theme = {
    flavor = lib.mkOption {
      type = lib.types.enum [
        "mocha"
        "macchiato"
        "frappe"
        "latte"
      ];
      default = "mocha";
      description = ''
        Catppuccin flavor. The single switch for color across the whole
        desktop: it drives `catppuccin.flavor` (and through it every
        auto-enabled port) as well as `palette` below.
      '';
    };

    font = {
      mono = lib.mkOption {
        type = lib.types.str;
        default = "JetBrainsMono Nerd Font";
        description = "Monospace font";
      };

      size = lib.mkOption {
        type = lib.types.int;
        default = 14;
        description = "Base monospace font size in points";
      };
    };

    gap = lib.mkOption {
      type = lib.types.int;
      default = 16;
      description = "Window gap/padding size in pixels";
    };

    opacity.terminal = lib.mkOption {
      type = lib.types.float;
      default = 0.97;
      description = "Terminal background opacity (0.0 to 1.0)";
    };

    # ────────────────────────────────────────────────────────────────
    # Derived colors (read-only)
    #
    # For modules that have no catppuccin port and must be handed literal
    # colors. Everything else should let the catppuccin home-manager module
    # theme it; see `catppuccin.autoEnable` in home/default.nix.
    # ────────────────────────────────────────────────────────────────

    palette = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = lib.mapAttrs (_: c: c.hex) palette.${cfg.flavor}.colors;
      defaultText = "the active flavor's palette";
      description = "Color name to `#rrggbb`, e.g. `config.theme.palette.base`.";
    };

    accentHex = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = cfg.palette.${config.catppuccin.accent};
      defaultText = "the hex for `catppuccin.accent`";
      description = "Accent color as `#rrggbb`.";
    };
  };
}
