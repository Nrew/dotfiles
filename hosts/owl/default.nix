{
  config,
  pkgs,
  lib,
  user,
  ...
}:

let
  # macOS wants the highlight colour as space-separated floats plus a name.
  # Taken from the home-manager theme so the desktop selection colour follows
  # `catppuccin.accent` along with everything else, instead of being a second
  # place a colour is written down.
  accentHex = lib.removePrefix "#" config.home-manager.users.${user}.theme.accentHex;
  channel = offset: toString ((lib.fromHexString (builtins.substring offset 2 accentHex)) / 255.0);
  highlightColor = "${channel 0} ${channel 2} ${channel 4} Purple";

  # Non-official Homebrew taps. Declared once and reused for both the tap
  # list and the trust store below so the two never drift apart.
  homebrewTaps = [
    "nikitabobko/tap" # Aerospace tap
    "felixkratz/formulae" # JankyBorders tap
  ];

  # Homebrew 6 enables HOMEBREW_REQUIRE_TAP_TRUST by default and refuses to load
  # formulae/casks from untrusted non-official taps. Activation handles this via
  # `trusted = true` on each tap below, which puts `trusted: true` in the Brewfile.
  #
  # This file is only for *interactive* shells. The trust store path depends on
  # XDG_CONFIG_HOME: set (interactive) resolves ~/.config/homebrew/trust.json,
  # unset (activation, since `sudo --preserve-env=PATH` drops it) resolves
  # ~/.homebrew/trust.json. `brew bundle --force-cleanup` calls Trust.replace!,
  # rewriting whichever store it resolved from the Brewfile alone — so seeding
  # ~/.homebrew is pointless, but seeding ~/.config keeps interactive `brew`
  # working. Both are written below so neither can go stale.
  brewTrustFile = pkgs.writeText "homebrew-trust.json" (
    builtins.toJSON {
      trustedtaps = homebrewTaps;
    }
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
        # System Settings > Appearance. nix-darwin has no first-class options
        # for these, and without them the desktop UI keeps macOS's default blue
        # accent and selection colour — the last part of the system that was
        # not catppuccin.
        NSGlobalDomain = {
          AppleAccentColor = 5; # Purple: closest of macOS's eight to mauve
          AppleHighlightColor = highlightColor; # Exact accent hex for selections
        };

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

        # Safari: same for the unified address/search bar. Safari is sandboxed,
        # so this only takes effect if the activation user has Full Disk Access;
        # harmless otherwise.
        "com.apple.Safari" = {
          UniversalSearchEnabled = false;
          SuppressSearchSuggestions = true;
          SendDoNotTrackHTTPHeader = true;
        };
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
      "felixkratz/formulae/borders" # JankyBorders: focused-window outline, launched by aerospace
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
      "aerospace"
      "claude-code@latest"
    ];
    # `trusted = true` adds `trusted: true` to each Brewfile tap entry, which is
    # what lets `brew bundle` load these taps' casks during activation. Without
    # it, Trust.replace! keeps only fully-qualified entries (bundle/trust.rb:
    # unqualified names cannot be mapped to a tap), dropping both taps and making
    # the `brew cleanup` subprocess fail on nikitabobko/tap/aerospace.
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

    for trustDir in "/Users/${user}/.homebrew" "/Users/${user}/.config/homebrew"; do
      mkdir -p "$trustDir"
      cp -f ${brewTrustFile} "$trustDir/trust.json"
      cp -f ${brewEnvFile} "$trustDir/brew.env"
      chown ${user} "$trustDir" "$trustDir/trust.json" "$trustDir/brew.env"
      chmod 0600 "$trustDir/trust.json"
      chmod 0644 "$trustDir/brew.env"
    done
  '';
}
