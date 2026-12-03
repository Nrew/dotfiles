{
  pkgs,
  lib,
  user,
  ...
}:

let
  # Homebrew 6 sets HOMEBREW_REQUIRE_TAP_TRUST, refusing to load formulae and
  # casks from taps outside homebrew/core and homebrew/cask — which aborts
  # activation. `trusted = true` adds that to the Brewfile entry; nix-darwin's
  # option is a bool, so it cannot express upstream's per-cask trust. Empty —
  # everything installed below is homebrew/core or homebrew/cask — but kept so
  # adding one stays a single line:
  #
  #   homebrewTaps = [ "someone/tap" ];
  homebrewTaps = [ ];

  # Only for interactive brew, which ignores the Brewfile.
  brewTrustFile = pkgs.writeText "homebrew-trust.json" (
    builtins.toJSON { trustedtaps = homebrewTaps; }
  );

  # Declarative alternative to `brew analytics off`, which mutates brew's git
  # repo. Also in environment.variables; brew.env is what covers the sudo
  # activation run, which inherits no user env.
  brewEnvFile = pkgs.writeText "brew.env" ''
    HOMEBREW_NO_ANALYTICS=1
    HOMEBREW_NO_INSECURE_REDIRECT=1
    HOMEBREW_NO_ENV_HINTS=1
  '';
in
{
  # Enable Nix-Homebrew configuration
  nix-homebrew = {
    inherit user; # Homebrew installed for the current user
    enable = true;
    autoMigrate = true; # Automatically migrate old Homebrew packages
  };

  # ────────────────────────────────────────────────────────────────
  # Homebrew-Specific Settings
  # ────────────────────────────────────────────────────────────────
  # @see:
  #   - https://github.com/ryan4yin/nix-config
  #
  #  NOTE: Your can find all available options in:
  #    https://daiderd.com/nix-darwin/manual/index.html
  #
  #  NOTE: To remove the uninstalled APPs icon from Launchpad:
  #    1. `sudo nix store gc --debug` & `sudo nix-collect-garbage --delete-old`
  #    2. click on the uninstalled APP's icon in Launchpad, it will show a question mark
  #    3. if the app starts normally:
  #        1. right click on the running app's icon in Dock, select "Options" -> "Show in Finder" and delete it
  #    4. hold down the Option key, a `x` button will appear on the icon, click it to remove the icon
  # ────────────────────────────────────────────────────────────────

  homebrew = {
    enable = true;
    brews = [
      # Install CLI tools via Homebrew
      # `brew install`
      "mas"
      "lua"
      "switchaudio-osx"
      "nowplaying-cli"
    ];
    casks = [
      # Install GUI apps via Homebrew
      # `brew install --cask`
      "discord"
      "obsidian"
      "raycast"
      "visual-studio-code"
      "sf-symbols"
      "font-sf-mono"
      "font-sf-pro"
      "zen"
      "claude-code@latest"
    ];
    taps = map (name: {
      inherit name;
      trusted = true;
    }) homebrewTaps;
    masApps = { }; # Add any macOS App Store apps here
    onActivation = {
      cleanup = "zap"; # Cleanup unused Homebrew packages on activation
      autoUpdate = true; # Automatically update Homebrew packages
      upgrade = true; # Automatically upgrade Homebrew packages
    };
  };

  # Runs before the homebrew step, so brew.env and trust.json exist by the time
  # `brew bundle` reads them.
  system.activationScripts.extraActivation.text = lib.mkAfter ''
    # Which path brew resolves depends on XDG_CONFIG_HOME: interactive shells
    # get ~/.config/homebrew, activation runs under sudo without it and falls
    # back to ~/.homebrew. Write both.
    for brewDir in "/Users/${user}/.homebrew" "/Users/${user}/.config/homebrew"; do
      mkdir -p "$brewDir"
      cp -f ${brewEnvFile} "$brewDir/brew.env"
      chown ${user} "$brewDir" "$brewDir/brew.env"
      chmod 0644 "$brewDir/brew.env"
    # Guarded: with no taps this would write an empty store and drop anything
    # trusted by hand with `brew tap --trust`.
    ${lib.optionalString (homebrewTaps != [ ]) ''
      cp -f ${brewTrustFile} "$brewDir/trust.json"
      chown ${user} "$brewDir/trust.json"
      chmod 0600 "$brewDir/trust.json"
    ''}
    done
  '';
}
