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

    # Upstream otherwise symlinks ~/.cache/nix-index/files into the store.
    # Running `nix-index` by hand would replace that symlink with a real file
    # and the next home-manager switch would abort on it being "in the way" —
    # for no benefit, since nix-locate and comma are wrapped with
    # NIX_INDEX_DATABASE pointing at the store copy and never read that path.
    symlinkToCacheHome = false;
  };

  programs.nix-index-database.comma.enable = true;
}
