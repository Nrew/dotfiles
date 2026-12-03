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
in
{
  # Enable Nix-Homebrew configuration
  nix-homebrew = {
    inherit user; # Homebrew installed for the current user
    enable = true;
    # Left to homebrew.enable*Integration below; both would eval shellenv twice.
    enableBashIntegration = false;
    enableZshIntegration = false;

    # Baked into the brew launcher, so every run gets them, activation's too.
    extraEnv = {
      HOMEBREW_NO_ANALYTICS = "1";
      HOMEBREW_NO_INSECURE_REDIRECT = "1";
      HOMEBREW_NO_ENV_HINTS = "1";
    };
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
    enableBashIntegration = true;
    enableZshIntegration = true;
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

  # trust.json has no system-wide path: brew uses ~/.homebrew under sudo and
  # ~/.config/homebrew otherwise. Skipped with no taps so hand-trusted ones
  # survive.
  system.activationScripts.extraActivation.text = lib.mkIf (homebrewTaps != [ ]) (
    lib.mkAfter ''
      for brewDir in "/Users/${user}/.homebrew" "/Users/${user}/.config/homebrew"; do
        /usr/bin/install -d -o ${user} -g staff "$brewDir"
        /usr/bin/install -m 0600 -o ${user} -g staff ${brewTrustFile} "$brewDir/trust.json"
      done
    ''
  );
}
