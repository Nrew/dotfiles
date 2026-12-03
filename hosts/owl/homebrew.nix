{
  pkgs,
  lib,
  user,
  ...
}:

let
  # Homebrew 6 refuses formulae and casks from untrusted third-party taps,
  # which aborts activation.
  homebrewTaps = [ ];

  # For interactive brew, which ignores the Brewfile.
  brewTrustFile = pkgs.writeText "homebrew-trust.json" (
    builtins.toJSON { trustedtaps = homebrewTaps; }
  );
in
{
  nix-homebrew = {
    inherit user;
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

  homebrew = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    brews = [
      "mas"
      "lua"
      "switchaudio-osx"
      "nowplaying-cli"
    ];
    casks = [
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
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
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
