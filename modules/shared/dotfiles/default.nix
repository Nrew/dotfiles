{ config, lib, ... }:
{
  # Where this repo is checked out. Load-bearing for anything that has to act
  # on the working tree rather than the store copy: nh, the out-of-store neovim
  # symlink and lockfile, and the `conf` alias.
  options.dotfiles.path = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/.config/dotfiles";
    defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/.config/dotfiles"'';
    description = "Absolute path of the dotfiles checkout.";
  };
}
