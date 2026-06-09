{ pkgs, user, ... }:

{
  # ───────────────────────────────────────────────────────────────────────────────
  # Shared Settings
  # ───────────────────────────────────────────────────────────────────────────────

  imports = [
    ../shared.nix
  ];

  # ───────────────────────────────────────────────────────────────────────────────
  # Hardware & Boot
  # Placeholders so the configuration evaluates before the machine exists.
  # After installing NixOS on Crow, replace this section with the generated
  # hardware-configuration.nix (nixos-generate-config).
  # ───────────────────────────────────────────────────────────────────────────────

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  networking.hostName = "crow";
  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";

  # ───────────────────────────────────────────────────────────────────────────────
  # Users
  # ───────────────────────────────────────────────────────────────────────────────

  programs.zsh.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    home = "/home/${user}";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  # ───────────────────────────────────────────────────────────────────────────────
  # Services
  # Add desktop environment, window manager, and audio here once Crow's
  # hardware and distro details are known.
  # ───────────────────────────────────────────────────────────────────────────────

  services.openssh.enable = true;

  # Garbage collection on a systemd timer
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Set once at first install. Do not change afterwards.
  system.stateVersion = "26.05";
}
