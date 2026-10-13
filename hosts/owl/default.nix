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
  # ───────────────────────────────────────────────────────────────────────────────
  # Shared-Specific Settings
  # ───────────────────────────────────────────────────────────────────────────────

  imports = [
    ../shared.nix
    ./aerospace.nix
  ];

  # ───────────────────────────────────────────────────────────────────────────────
  # macOS-Specific Settings
  # ───────────────────────────────────────────────────────────────────────────────

  # Enable Nix-Homebrew configuration
  nix-homebrew = {
    inherit user; # Homebrew installed for the current user
    enable = true;
    autoMigrate = true; # Automatically migrate old Homebrew packages
  };

  # User configuration
  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
    isHidden = false;
    shell = pkgs.zsh;
  };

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

  # Garbage collection on a launchd schedule
  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 2;
      Minute = 0;
    };
    options = "--delete-older-than 30d";
  };

  # Hard-links identical store files, an hour after nix.gc so they never overlap.
  nix.optimise = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
  };

  # ───────────────────────────────────────────────────────────────────────────────
  # macOS System Settings
  # NOTE: Some options are not supported by nix-darwin directly, manually configure
  #   1. To avoid conflicts with neovim, disable ctrl + up/down/left/right
  # ───────────────────────────────────────────────────────────────────────────────

  system = {
    # Set once when this machine was first configured. Do not change.
    stateVersion = 4;

    checks.verifyNixPath = false;
    primaryUser = user;
    startup.chime = false; # No boot chime
    defaults = {
      ".GlobalPreferences" = { };
      LaunchServices = {
        LSQuarantine = false; # Disable quarantine for downloaded files
      };
      NSGlobalDomain = {
        _HIHideMenuBar = true; # Hide the menu bar
        AppleInterfaceStyle = "Dark"; # Use dark mode by default
        AppleShowAllExtensions = true; # Show all file extensions
        AppleICUForce24HourTime = true; # Use 24-hour time format
        KeyRepeat = 2; # Set faster key repeat rate
        InitialKeyRepeat = 15; # Shorten the delay before repeat starts
        ApplePressAndHoldEnabled = false; # Hold-to-repeat instead of the accent popover (vim)
        AppleKeyboardUIMode = 3; # Full keyboard access to every control
        # Auto-capitalisation and smart dash/period/quote substitution mangle
        # code pasted into GUI fields.
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSNavPanelExpandedStateForSaveMode = true; # Expanded save dialogs by default
        NSDocumentSaveNewDocumentsToCloud = false; # Save locally, not to iCloud
        AppleSpacesSwitchOnActivate = false; # Leave workspace switching to aerospace
      };
      trackpad.TrackpadThreeFingerDrag = true; # Enable three-finger drag gesture
      finder = {
        AppleShowAllFiles = true; # Show hidden files
        CreateDesktop = false; # Disable icons on the desktop
        FXDefaultSearchScope = "SCcf"; # Set default Finder search scope to "Current Folder"
        FXEnableExtensionChangeWarning = false; # Disable warnings for changing file extensions
        FXPreferredViewStyle = "Nlsv"; # Set default Finder view style to list view
        QuitMenuItem = true; # Allow quitting Finder via Command+Q
        ShowPathbar = true; # Show the path bar in Finder
        ShowStatusBar = true; # Show the status bar in Finder
        _FXShowPosixPathInTitle = true; # Show POSIX paths in the title bar
        _FXSortFoldersFirst = true; # Sort folders first
      };
      dock = {
        autohide = true; # Auto-hide the dock
        expose-animation-duration = 0.15; # Speed up Mission Control animation
        show-recents = false; # Disable recent apps in the dock
        showhidden = true; # Show hidden apps as translucent
        # persistent-apps = [                   # Add pinned apps
        #     "/Applications/Discord.app"
        #     "${pkgs.kitty}/Applications/kitty.app"
        # ];
        tilesize = 30; # Set dock tile size

        # wvous-bl-corner = 1;                  # Configure hot corners (bottom-left: Mission Control)
        # wvous-br-corner = 1;                  # Configure hot corners (bottom-right: Mission Control)
        # wvous-tl-corner = 1;                  # Configure hot corners (top-left: Mission Control)
        # wvous-tr-corner = 1;                  # Configure hot corners (top-right: Mission Control)
      };
      # macOS ships its own tiling and Stage Manager, both of which grab windows
      # out from under aerospace. Turn the lot off.
      WindowManager = {
        GloballyEnabled = false; # Stage Manager
        EnableTilingByEdgeDrag = false;
        EnableTopTilingByEdgeDrag = false;
        EnableTilingOptionAccelerator = false;
        EnableTiledWindowMargins = false;
        StandardHideDesktopIcons = false;
        EnableStandardClickToShowDesktop = false;
      };

      # The menu bar is hidden (_HIHideMenuBar), so this only affects Control
      # Centre itself.
      controlcenter = {
        BatteryShowPercentage = true;
        Bluetooth = true;
        Sound = true;
        NowPlaying = false;
      };

      CustomUserPreferences = {
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true; # Disable .DS_Store files on network volumes
          DSDontWriteUSBStores = true; # Disable .DS_Store files on USB drives
        };

        # Privacy domains below have no first-class nix-darwin options.

        # Privacy & Security > Apple Advertising
        "com.apple.AdLib" = {
          allowApplePersonalizedAdvertising = false;
          allowIdentifierForAdvertising = false;
          forceLimitAdTracking = true;
        };

        # Analytics & Improvements. Booleans only: the matching *Version keys
        # record which consent sheet the choice belongs to, and macOS 26 writes
        # 18. Pinning the 4 that older recipes use would downgrade it on every
        # switch and can re-trigger the consent prompt.
        "com.apple.SubmitDiagInfo" = {
          AutoSubmit = false;
          ThirdPartyDataSubmit = false;
        };

        # Improve Siri & Dictation. 2 = opted out, distinct from unset.
        "com.apple.assistant.support"."Siri Data Sharing Opt-In Status" = 2;

        # Stop sending search-field keystrokes to Apple.
        "com.apple.lookup.shared".LookupSuggestionsDisabled = true;
        "com.apple.Spotlight".suggestionsEnabled = false;

        # No com.apple.Safari block on purpose: it is sandboxed, so `defaults`
        # cannot write its container without Full Disk Access, and it exits
        # non-zero — which aborts the whole switch under `set -e`.
      };

      screencapture = {
        location = "~/Pictures/Screenshots"; # Set default screenshot location
        type = "png"; # Set default screenshot format
      };
    };
  };

  # ────────────────────────────────────────────────────────────────
  # macOS-Specific System-Level Packages
  # ────────────────────────────────────────────────────────────────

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
    # Machine-wide half of Analytics & Improvements; booleans only, as above.
    # Written by hand because the path contains a space and
    # CustomSystemPreferences interpolates the domain unquoted
    # (nix-darwin defaults-write.nix:9), splitting the command.
    crashReporterPlist="/Library/Application Support/CrashReporter/DiagnosticMessagesHistory"
    for key in AutoSubmit ThirdPartyDataSubmit; do
      /usr/bin/defaults write "$crashReporterPlist" "$key" -bool false
    done
    /bin/chmod 0644 "$crashReporterPlist.plist"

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
