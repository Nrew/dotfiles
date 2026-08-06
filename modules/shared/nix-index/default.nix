{ inputs, ... }:
{
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  # Answers "which package provides this binary". Two entry points:
  #
  #   <unknown command>   command-not-found suggests the package and how to run it
  #   , <command>         run a program once without installing it
  #   nix-locate bin/foo  search the index directly
  #
  # The database comes from the nix-index-database flake rather than being
  # built locally, so it is populated from the first switch and refreshed
  # whenever the input is updated.
  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.nix-index-database.comma.enable = true;
}
