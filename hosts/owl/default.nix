{ user, ... }:

{
  # ───────────────────────────────────────────────────────────────────────────────
  # Shared-Specific Settings
  # ───────────────────────────────────────────────────────────────────────────────

  imports = [
    ../shared.nix
    ./aerospace.nix
    ./defaults.nix
    ./homebrew.nix
  ];

  # ───────────────────────────────────────────────────────────────────────────────
  # macOS-Specific Settings
  # ───────────────────────────────────────────────────────────────────────────────

  # home-manager's homeDirectory; other user fields only apply to knownUsers.
  users.users.${user}.home = "/Users/${user}";

  environment.variables.LANG = "en_US.UTF-8";

  # TouchID for sudo. reattach (pam_reattach) is what makes it work inside
  # tmux, which every kitty window runs; without it sudo falls back to the
  # password prompt there.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # environment.variables reaches shells only (sourced from /etc/zshrc); this
  # covers anything started from the Dock, Spotlight or a launchd agent.
  launchd.user.envVariables = import ../telemetry-env.nix;

  # Store maintenance schedule (settings in ../shared.nix): Sundays.
  nix.gc.interval = {
    Weekday = 0;
    Hour = 2;
    Minute = 0;
  };
  nix.optimise.interval = {
    Weekday = 0;
    Hour = 3;
    Minute = 0;
  };

  # ───────────────────────────────────────────────────────────────────────────────
  # macOS System Settings
  # ───────────────────────────────────────────────────────────────────────────────

  system = {
    # Set once when this machine was first configured. Do not change.
    stateVersion = 4;

    checks.verifyNixPath = false;
    primaryUser = user;
    startup.chime = false; # No boot chime
  };

  # ────────────────────────────────────────────────────────────────
  # macOS-Specific System-Level Packages
  # ────────────────────────────────────────────────────────────────
}
