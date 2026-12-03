{
  config,
  lib,
  user,
  ...
}:

let
  asUser = "launchctl asuser \"$(id -u -- ${user})\" sudo --user=${user} --";

  # Mission Control (32, 34), application windows (33, 35) and move a Space
  # left/right (79-82): ctrl + arrows, which terminal apps should receive.
  disabledHotkeys = [
    32
    33
    34
    35
    79
    80
    81
    82
  ];
in
{
  system.defaults = {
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
      # screencapture neither expands ~ nor creates the directory.
      location = "/Users/${user}/Pictures/Screenshots";
      type = "png"; # Set default screenshot format
    };
  };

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

    /usr/bin/install -d -o ${user} -g staff "${config.system.defaults.screencapture.location}"
  '';

  # After the defaults steps, so activateSettings applies those too.
  system.activationScripts.postActivation.text = lib.mkAfter ''
    # Merged key by key: CustomUserPreferences would replace the whole
    # AppleSymbolicHotKeys dict and reset every other shortcut.
    for key in ${lib.concatMapStringsSep " " toString disabledHotkeys}; do
      ${asUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$key" '<dict><key>enabled</key><false/></dict>'
    done
    ${asUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';
}
