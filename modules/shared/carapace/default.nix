{ ... }:
{
  programs.carapace = {
    enable = true;

    # Otherwise carapace takes over every command it knows; git and nix ship
    # better completions of their own.
    environment.CARAPACE_EXCLUDES = "git,nix";
  };
}
