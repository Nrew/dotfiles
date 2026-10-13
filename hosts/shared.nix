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
  #
  # These reach shell sessions and their children. hosts/owl additionally feeds
  # the telemetry set to launchd so GUI-launched apps are covered; see
  # ./telemetry-env.nix for why one mechanism is not enough.
  # ────────────────────────────────────────────────────────────────

  environment.variables = {
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
  }
  // import ./telemetry-env.nix;

  # ────────────────────────────────────────────────────────────────
  # Nix Settings
  # ────────────────────────────────────────────────────────────────

  nixpkgs.config.allowUnfree = true;

  nix = {
    # Both hosts collect and optimise the store weekly, optimising an hour
    # after collection so the two never overlap. Only the schedule is set per
    # host: launchd takes calendar intervals, systemd takes OnCalendar strings.
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;

    settings = {
      # Each platform's administrators group. NixOS only trusts root by
      # default, so wheel has to be listed just as @admin does on macOS.
      trusted-users = [
        user
        (if pkgs.stdenv.hostPlatform.isDarwin then "@admin" else "@wheel")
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
