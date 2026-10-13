{ config, ... }:
{
  programs.nh = {
    enable = true;

    # The checkout, not the store, so nh acts on the working tree.
    # `flake` covers both `nh darwin` on Owl and `nh os` on Crow.
    flake = config.dotfiles.path;

    # nix.gc on each host already schedules collection.
    clean.enable = false;
  };
}
