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
      verboseEcho "Wallpaper missing, skipping: ${wallpaper}"
    else
      current=$(/usr/bin/osascript -e \
        'tell application "System Events" to get picture of current desktop' 2>/dev/null || true)

      if [ "$current" != ${lib.escapeShellArg wallpaper} ]; then
        run /usr/bin/osascript -e \
          'tell application "System Events" to set picture of every desktop to "${wallpaper}"' \
          || verboseEcho "Could not set wallpaper — grant Automation access to the terminal, or set it manually."
      fi
    fi
  '';
}
