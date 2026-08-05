{ config, ... }:
{
  # A rust reimplementation of darwin-rebuild/nixos-rebuild. The reason to want
  # it is `nh darwin switch`, which diffs the closure against the running
  # generation and prints what actually changes before activating — the step
  # `apps/*/build-switch` has no equivalent for.
  #
  #   nh darwin switch      build + diff + activate
  #   nh darwin build       build + diff only
  #   nh search <pkg>       fast package search
  #   nh clean all          GC with gcroot cleanup
  programs.nh = {
    enable = true;

    # Points at the working checkout, not the store, so `nh` acts on whatever
    # is currently in the tree rather than a snapshot.
    darwinFlake = "${config.home.homeDirectory}/.config/dotfiles";

    # GC is already on a launchd schedule in hosts/owl; leaving nh's own timer
    # off avoids two things collecting the same store.
    clean.enable = false;
  };
}
