{ pkgs, inputs, ... }:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.bloom;
    colorScheme = "custom";
    customColorScheme = {
      text               = "4c4f69"; # latte text
      subtext            = "6c6f85"; # latte subtext0
      main               = "eff1f5"; # latte base
      sidebar            = "e6e9ef"; # latte mantle
      player             = "eff1f5"; # latte base
      card               = "ccd0da"; # latte surface0
      shadow             = "dce0e8"; # latte crust
      selected-row       = "bcc0cc"; # latte surface1
      button             = "fe640b"; # latte peach
      button-active      = "e64553"; # latte maroon
      button-disabled    = "acb0be"; # latte surface2
      tab-active         = "fe640b"; # latte peach
      notification       = "fe640b"; # latte peach
      notification-error = "d20f39"; # latte red
      misc               = "8c8fa1"; # latte overlay1
      highlight-elevated = "ccd0da"; # latte surface0
    };
  };
}
