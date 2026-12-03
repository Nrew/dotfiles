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

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Store maintenance schedule (settings in ../shared.nix), matching Owl.
  nix.gc.dates = "Sun 02:00";
  nix.optimise.dates = [ "Sun 03:00" ];

  # Set once at first install. Do not change afterwards.
  system.stateVersion = "26.05";
}
