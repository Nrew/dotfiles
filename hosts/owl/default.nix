{
  pkgs,
  lib,
  user,
  ...
}:

let
  # Non-official Homebrew taps. Empty: aerospace and jankyborders were the last
  # two, and both now come from nixpkgs (see ./aerospace.nix). Kept as a list
  # rather than deleted so adding one later is a single line and none of the
  # trust handling below has to be rediscovered.
  #
  # Homebrew 6 turns on HOMEBREW_REQUIRE_TAP_TRUST, which refuses to load
  # formulae and casks from taps outside homebrew/core and homebrew/cask —
  # aborting activation. `trusted = true` puts `trusted: true` in the Brewfile
  # entry, which is what gets them loaded during `brew bundle`.
  #
  # Upstream now recommends trusting individual casks over whole repositories
  # (`tap "u/r", trusted: { cask: "x" }`), but nix-darwin's `trusted` option is
  # a plain bool, so whole-tap is all this can express today.
  #
  #   homebrewTaps = [ "someone/tap" ];
  homebrewTaps = [ ];

  # Homebrew rewrites its own trust store from the Brewfile during cleanup, so
  # this only exists to keep *interactive* `brew` working, where the Brewfile is
  # not consulted. Skipped entirely when there are no taps: an empty file would
  # be written for no gain, and would silently drop anything trusted by hand
  # with `brew tap --trust`.
  brewTrustFile = pkgs.writeText "homebrew-trust.json" (
    builtins.toJSON { trustedtaps = homebrewTaps; }
  );

  # Homebrew sources this on every invocation, including the `brew bundle` run
  # during activation. Opting out here (instead of `brew analytics off`, which
  # mutates the brew git repo) keeps the setting declarative and silences the
  # first-run analytics notice.
  #
  # Also set in environment.variables (hosts/shared.nix) so interactive shells
  # get them even if brew resolves a different config home; brew.env is what
  # covers the sudo activation run, which does not inherit the user's env.
  brewEnvFile = pkgs.writeText "brew.env" ''
    # No telemetry: analytics are Google Analytics + InfluxDB uploads.
    HOMEBREW_NO_ANALYTICS=1

    # Refuse HTTPS -> HTTP downgrades when fetching bottles and casks.
    HOMEBREW_NO_INSECURE_REDIRECT=1

    # Suppress the shell-environment hint block on every invocation.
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
    enable = true;
    user = user; # Homebrew installed for the current user
    autoMigrate = true; # Automatically migrate old Homebrew packages
  };

  # User configuration
  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
    isHidden = false;
    shell = pkgs.zsh;
  };

  # Enable TouchID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # environment.variables only reaches shells (nix-darwin sources it from
  # /etc/zshrc), so anything started from the Dock, Spotlight or a launchd
  # agent would miss the telemetry opt-out. launchd covers those.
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

  # Hard-link identical files in the store. Runs an hour after the GC above so
  # the two never overlap.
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
        NSAutomaticCapitalizationEnabled = false; # Leave typed text alone: these all
        NSAutomaticDashSubstitutionEnabled = false; # mangle code and commit messages
        NSAutomaticPeriodSubstitutionEnabled = false; # when pasted into GUI fields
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

        # ────────────────────────────────────────────────────────────
        # Privacy: no advertising identifier, no analytics sharing, no
        # keystrokes leaving the machine. nix-darwin has no first-class
        # options for these, hence the raw domains.
        # ────────────────────────────────────────────────────────────

        # System Settings > Privacy & Security > Apple Advertising.
        "com.apple.AdLib" = {
          allowApplePersonalizedAdvertising = false;
          allowIdentifierForAdvertising = false;
          forceLimitAdTracking = true;
        };

        # Privacy & Security > Analytics & Improvements: stop sharing crash and
        # usage data with Apple, and with third-party developers.
        # Only the booleans: the *Version keys record which consent-sheet
        # revision the choice belongs to, and macOS 26 writes 18. Forcing the
        # value 4 from an old recipe would downgrade it on every switch and
        # risks macOS treating the consent as stale and re-prompting.
        "com.apple.SubmitDiagInfo" = {
          AutoSubmit = false;
          ThirdPartyDataSubmit = false;
        };

        # "Improve Siri & Dictation" — 2 means explicitly opted out, which is
        # distinct from unset (never asked).
        "com.apple.assistant.support"."Siri Data Sharing Opt-In Status" = 2;

        # Spotlight/Lookup: do not send what is typed in the search field to
        # Apple for suggestions.
        "com.apple.lookup.shared".LookupSuggestionsDisabled = true;
        "com.apple.Spotlight".suggestionsEnabled = false;

        # Deliberately no com.apple.Safari block. Safari is sandboxed, so its
        # prefs live in ~/Library/Containers/com.apple.Safari/... which
        # `defaults` cannot write without Full Disk Access. It does not fail
        # softly: it exits non-zero, and the activation script runs under
        # `set -e`, so the whole switch aborts before home-manager runs.
        # Set search-suggestion options in Safari's own settings instead.
      };

      # The machine-wide analytics copy lives at a path containing a space, which
      # system.defaults.CustomSystemPreferences cannot express — nix-darwin's
      # writeDefault escapes the key and value but interpolates the domain raw
      # (modules/system/defaults-write.nix:8), so the command would split into
      # the wrong arguments. Written by hand below instead.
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

  # Homebrew reads its trust store and brew.env from $HOMEBREW_USER_CONFIG_HOME.
  # During activation `brew bundle` runs via sudo without XDG_CONFIG_HOME, so it
  # resolves ~/.homebrew; interactive shells set XDG_CONFIG_HOME and resolve
  # ~/.config/homebrew. Write both, ahead of the `homebrew` activation step
  # (extraActivation runs before the brew bundle step).
  # Silent: it is idempotent and ran on every switch, which was just noise.
  system.activationScripts.extraActivation.text = lib.mkAfter ''
    # Privacy & Security > Analytics: the machine-wide "Share Mac Analytics" and
    # "Share with App Developers" switches. Quoted properly, unlike what
    # system.defaults.CustomSystemPreferences would generate for this path.
    # Booleans only — the OS owns the matching *Version keys (18 on macOS 26).
    crashReporterPlist="/Library/Application Support/CrashReporter/DiagnosticMessagesHistory"
    for key in AutoSubmit ThirdPartyDataSubmit; do
      /usr/bin/defaults write "$crashReporterPlist" "$key" -bool false
    done
    /bin/chmod 0644 "$crashReporterPlist.plist"

    # Which of the two brew resolves depends on XDG_CONFIG_HOME: interactive
    # shells set it and get ~/.config/homebrew, while activation runs under
    # `sudo --preserve-env=PATH`, which drops it, so brew falls back to
    # ~/.homebrew. Both are written so neither can go stale.
    for brewDir in "/Users/${user}/.homebrew" "/Users/${user}/.config/homebrew"; do
      mkdir -p "$brewDir"
      cp -f ${brewEnvFile} "$brewDir/brew.env"
      chown ${user} "$brewDir" "$brewDir/brew.env"
      chmod 0644 "$brewDir/brew.env"
    ${lib.optionalString (homebrewTaps != [ ]) ''
      cp -f ${brewTrustFile} "$brewDir/trust.json"
      chown ${user} "$brewDir/trust.json"
      chmod 0600 "$brewDir/trust.json"
    ''}
    done
  '';
}
