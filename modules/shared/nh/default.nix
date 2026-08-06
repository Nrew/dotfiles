{ config, ... }:
{
  programs.nh = {
    enable = true;

    # The checkout, not the store, so nh acts on the working tree.
    darwinFlake = "${config.home.homeDirectory}/.config/dotfiles";

    # nix.gc in hosts/owl already schedules collection.
    clean.enable = false;
  };
}
