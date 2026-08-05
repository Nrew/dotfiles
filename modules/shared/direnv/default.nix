{ ... }:
{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;

    # Caches `use flake` evaluations and keeps a GC root for them, so entering a
    # project shell does not re-evaluate the flake or lose it to nix-collect-
    # garbage. Without this direnv on nix is slow enough to be unusable.
    nix-direnv.enable = true;

    # direnv is noisy by default: every cd into a project dumps the exported
    # environment.
    silent = true;
  };
}
