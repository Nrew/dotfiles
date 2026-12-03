{ user, ... }:

{
  imports = [
    ../shared.nix
    ./aerospace.nix
    ./defaults.nix
    ./homebrew.nix
  ];

  # home-manager's homeDirectory; other user fields only apply to knownUsers.
  users.users.${user}.home = "/Users/${user}";

  environment.variables.LANG = "en_US.UTF-8";

  # reattach (pam_reattach) makes TouchID work inside tmux, which every kitty
  # window runs.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # environment.variables only reaches shells; this covers anything started
  # from the Dock, Spotlight or a launchd agent.
  launchd.user.envVariables = import ../telemetry-env.nix;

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

  system = {
    # Set once when this machine was first configured. Do not change.
    stateVersion = 4;

    # Looks for <darwin-config> on NIX_PATH, which flakes never set.
    checks.verifyNixPath = false;
    primaryUser = user;
    startup.chime = false;
  };
}
