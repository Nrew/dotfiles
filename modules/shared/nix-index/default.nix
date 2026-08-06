{ inputs, ... }:
{
  # Prebuilt database from the flake input; generating one locally takes tens
  # of minutes and then goes stale.
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;

    # Upstream symlinks ~/.cache/nix-index/files into the store. Running
    # `nix-index` by hand would replace it with a real file and the next switch
    # would abort on it. Nothing reads it: NIX_INDEX_DATABASE is baked into the
    # nix-locate and comma wrappers.
    symlinkToCacheHome = false;
  };

  programs.nix-index-database.comma.enable = true;
}
