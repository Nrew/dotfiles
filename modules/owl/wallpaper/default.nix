{ config, lib, ... }:

let
  # Referenced from the repo checkout rather than the nix store on purpose: a
  # store path would change on every rebuild (re-setting the wallpaper each
  # time) and would be deleted by `nix-collect-garbage`, leaving macOS pointing
  # at a path that no longer exists. Same reasoning as the neovim lua tree.
  wallpaper = "${config.home.homeDirectory}/.config/dotfiles/images/wallpapers/MochaInk.png";
in
{
  # macOS keeps the desktop picture in a private store that `defaults` no longer
  # writes, so System Events is the only scriptable route. Setting it needs
  # Automation permission, which macOS prompts for once; a denial must not fail
  # the whole activation, hence the guard.
  home.activation.setWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -f ${lib.escapeShellArg wallpaper} ]; then
      echo "warning: wallpaper missing, skipping: ${wallpaper}" >&2
    # A failed read means Automation access was denied, not that the wallpaper
    # differs. Re-setting on every switch would be pointless and, on Tahoe,
    # each programmatic set can turn "Show on all Spaces" back off — so treat
    # an unreadable value as "leave it alone" and say so loudly enough to see.
    elif ! current=$(/usr/bin/osascript -e \
      'tell application "System Events" to get picture of current desktop' 2>/dev/null); then
      echo "warning: could not read the desktop picture; wallpaper left unmanaged." >&2
      echo "         Grant Automation access for System Events, or set it manually." >&2
    elif [ "$current" != ${lib.escapeShellArg wallpaper} ]; then
      run /usr/bin/osascript -e \
        'tell application "System Events" to set picture of every desktop to "${wallpaper}"' \
        || echo "warning: setting the wallpaper failed; set it manually." >&2
    fi
  '';
}
