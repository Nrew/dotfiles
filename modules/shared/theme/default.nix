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
  # spicetify, fastfetch) follow `theme.catppuccin.flavor` instead of carrying
  # hardcoded hex that silently drifts when the flavor changes.
  palette = builtins.fromJSON (
    builtins.readFile "${
      inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.palette
    }/palette.json"
  );
in
{
  options.theme = {
    enable = lib.mkEnableOption "theme configuration options";

    # Color scheme selection
    colorScheme = lib.mkOption {
      type = lib.types.enum [
        "catppuccin"
        "rose-pine"
        "nord"
        "gruvbox"
        "tokyo-night"
      ];
      default = "catppuccin";
      description = "Color scheme to use across all applications";
    };

    # Catppuccin flavor (when colorScheme is catppuccin)
    catppuccin.flavor = lib.mkOption {
      type = lib.types.enum [
        "mocha"
        "macchiato"
        "frappe"
        "latte"
      ];
      default = "mocha";
      description = "Catppuccin flavor variant";
    };

    # Rose Pine variant (when colorScheme is rose-pine)
    rosePine.variant = lib.mkOption {
      type = lib.types.enum [
        "main"
        "moon"
        "dawn"
      ];
      default = "main";
      description = "Rose Pine variant";
    };

    # Font configuration
    font = {
      mono = lib.mkOption {
        type = lib.types.str;
        default = "JetBrainsMono Nerd Font";
        description = "Monospace font";
      };
      sans = lib.mkOption {
        type = lib.types.str;
        default = "Inter";
        description = "Sans-serif font";
      };
      size = {
        small = lib.mkOption {
          type = lib.types.int;
          default = 12;
          description = "Small font size";
        };
        normal = lib.mkOption {
          type = lib.types.int;
          default = 14;
          description = "Normal font size";
        };
        large = lib.mkOption {
          type = lib.types.int;
          default = 16;
          description = "Large font size";
        };
      };
    };

    # Visual spacing
    borderRadius = lib.mkOption {
      type = lib.types.int;
      default = 8;
      description = "Border radius in pixels";
    };

    gap = lib.mkOption {
      type = lib.types.int;
      default = 16;
      description = "Gap/padding size in pixels";
    };

    # Opacity settings
    opacity = {
      terminal = lib.mkOption {
        type = lib.types.float;
        default = 0.97;
        description = "Terminal background opacity (0.0 to 1.0)";
      };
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
      default = lib.mapAttrs (_: c: c.hex) palette.${cfg.catppuccin.flavor}.colors;
      defaultText = "the active catppuccin flavor's palette";
      description = ''
        Color name to `#rrggbb` for the active catppuccin flavor, e.g.
        `config.theme.palette.base`. Always catppuccin-derived: the other
        `colorScheme` values only affect which catppuccin ports auto-enable.
      '';
    };

    accentHex = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = cfg.palette.${config.catppuccin.accent};
      defaultText = "the hex for `catppuccin.accent`";
      description = "Accent color as `#rrggbb`.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Export theme info for use in other modules
    home.sessionVariables = {
      THEME_COLOR_SCHEME = cfg.colorScheme;
      THEME_VARIANT =
        if cfg.colorScheme == "catppuccin" then
          cfg.catppuccin.flavor
        else if cfg.colorScheme == "rose-pine" then
          cfg.rosePine.variant
        else
          "default";
    };
  };
}
