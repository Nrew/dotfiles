{ pkgs, user, ... }:
{
  # ────────────────────────────────────────────────────────────────
  # System Packages
  # ────────────────────────────────────────────────────────────────

  environment.systemPackages = with pkgs; [
    git
    git-lfs
    cmake
    cargo
    texinfo

    (python3.withPackages (
      ps: with ps; [
        pip
        virtualenv
      ]
    ))
  ];

  # ────────────────────────────────────────────────────────────────
  # Fonts Configuration
  # ────────────────────────────────────────────────────────────────

  fonts = {
    packages = with pkgs; [
      maple-mono.truetype
      maple-mono.NF-unhinted
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.iosevka
    ];
  };

  # ────────────────────────────────────────────────────────────────
  # Environment Variables
  # ────────────────────────────────────────────────────────────────

  environment.variables = {
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
    HOMEBREW_NO_ANALYTICS = "1";
  };

  # ────────────────────────────────────────────────────────────────
  # Nix Settings
  # ────────────────────────────────────────────────────────────────

  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      trusted-users = [
        "@admin"
        user
      ];
      substituters = [
        "https://nix-community.cachix.org"
        "https://catppuccin.cachix.org"
        "https://cache.nixos.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCUSeBc="
        "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
}
