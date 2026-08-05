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

  # ────────────────────────────────────────────────────────────────
  # Telemetry Opt-Out
  #
  # Set system-wide rather than in home-manager so tools launched outside an
  # interactive shell (editors, LSP servers, build hooks, launchd agents) are
  # covered too. Each of these is honoured by the tool named in the comment;
  # they are inert when that tool is not installed, so the list can stay ahead
  # of what is actually on the machine.
  #
  # Homebrew additionally gets these through brew.env (hosts/owl), because its
  # activation runs under sudo and does not inherit this environment.
  # ────────────────────────────────────────────────────────────────

  environment.variables = {
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";

    # consoledonottrack.com — honoured by an increasing number of CLIs, and the
    # single most useful one to set.
    DO_NOT_TRACK = "1";

    HOMEBREW_NO_ANALYTICS = "1";

    # Node/web toolchains, which are the worst offenders for phoning home.
    NEXT_TELEMETRY_DISABLED = "1";
    NUXT_TELEMETRY_DISABLED = "1";
    GATSBY_TELEMETRY_DISABLED = "1";
    ASTRO_TELEMETRY_DISABLED = "1";
    NG_CLI_ANALYTICS = "false";

    # npm/yarn postinstall funding and ad banners.
    DISABLE_OPENCOLLECTIVE = "1";
    ADBLOCK = "1";

    # .NET and PowerShell, should either ever be installed.
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    POWERSHELL_TELEMETRY_OPTOUT = "1";

    # HashiCorp tools' update/version check ("checkpoint") service.
    CHECKPOINT_DISABLE = "1";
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
