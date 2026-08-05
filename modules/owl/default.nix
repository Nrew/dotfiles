{ ... }:

{
  # macOS-specific home-manager configuration for Owl.
  #
  # AeroSpace and JankyBorders are not here: nix-darwin has first-class
  # services for both, so they are configured at the system level in
  # hosts/owl/aerospace.nix and run under launchd.
  imports = [ ];
}
