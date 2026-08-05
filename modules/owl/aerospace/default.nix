{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
let
  # Catppuccin palette as published by the catppuccin/nix flake. Reading the
  # JSON here lets the JankyBorders colors track whatever flavor/accent are set
  # globally (home/default.nix) instead of hardcoding hex in aerospace.toml.
  palette = builtins.fromJSON (
    builtins.readFile "${inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.palette}/palette.json"
  );
  colors = palette.${config.theme.catppuccin.flavor}.colors;

  # JankyBorders wants 0xAARRGGBB (opaque); the palette stores "#RRGGBB".
  toBorderColor = name: "0xff${lib.removePrefix "#" colors.${name}.hex}";
in
{
  xdg.configFile."aerospace/aerospace.toml".source = pkgs.replaceVars ./config/aerospace.toml {
    activeColor = toBorderColor config.catppuccin.accent;
    inactiveColor = toBorderColor "surface1";
  };

  # Reload AeroSpace on switch so config changes take effect immediately.
  # Skips silently when AeroSpace is not installed (brew cask) or not running.
  home.activation.reloadAerospace = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    aerospace_bin="/opt/homebrew/bin/aerospace"
    if [ -x "$aerospace_bin" ] && /usr/bin/pgrep -x AeroSpace >/dev/null 2>&1; then
      run "$aerospace_bin" reload-config || verboseEcho "AeroSpace reload-config failed"
    fi
  '';
}
