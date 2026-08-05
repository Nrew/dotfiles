{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  # spicetify has no catppuccin port, so the scheme is written out by hand from
  # `theme.palette`, which tracks `theme.catppuccin.flavor`. The three entries
  # that were peach are the accent, so they follow `catppuccin.accent` too.
  inherit (config.theme) palette accentHex;

  # Spicetify wants bare hex; the palette stores "#rrggbb".
  hex = lib.removePrefix "#";
in
{
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.bloom;
    colorScheme = "custom";
    customColorScheme = {
      text = hex palette.text;
      subtext = hex palette.subtext0;
      main = hex palette.base;
      sidebar = hex palette.mantle;
      player = hex palette.base;
      card = hex palette.surface0;
      shadow = hex palette.crust;
      selected-row = hex palette.surface1;
      button = hex accentHex;
      button-active = hex palette.maroon;
      button-disabled = hex palette.surface2;
      tab-active = hex accentHex;
      notification = hex accentHex;
      notification-error = hex palette.red;
      misc = hex palette.overlay1;
      highlight-elevated = hex palette.surface0;
    };
  };
}
