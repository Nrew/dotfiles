{ lib, ... }:
{
  xdg.configFile."aerospace/aerospace.toml".source = ./config/aerospace.toml;

  # Reload AeroSpace on switch so config changes take effect immediately.
  # Skips silently when AeroSpace is not installed (brew cask) or not running.
  home.activation.reloadAerospace = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    aerospace_bin="/opt/homebrew/bin/aerospace"
    if [ -x "$aerospace_bin" ] && /usr/bin/pgrep -x AeroSpace >/dev/null 2>&1; then
      run "$aerospace_bin" reload-config || verboseEcho "AeroSpace reload-config failed"
    fi
  '';
}
