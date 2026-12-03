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
    LaunchServices.LSQuarantine = false;

    NSGlobalDomain = {
      _HIHideMenuBar = true;
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;
      AppleICUForce24HourTime = true;
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false; # hold-to-repeat instead of the accent popover (vim)
      AppleKeyboardUIMode = 3; # full keyboard access to every control
      # These mangle code pasted into GUI fields.
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSNavPanelExpandedStateForSaveMode = true;
      NSDocumentSaveNewDocumentsToCloud = false;
      AppleSpacesSwitchOnActivate = false; # workspace switching belongs to AeroSpace
    };

    trackpad.TrackpadThreeFingerDrag = true;

    finder = {
      AppleShowAllFiles = true;
      CreateDesktop = false;
      FXDefaultSearchScope = "SCcf"; # current folder
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv"; # list view
      QuitMenuItem = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      _FXShowPosixPathInTitle = true;
      _FXSortFoldersFirst = true;
    };

    dock = {
      autohide = true;
      expose-animation-duration = 0.15;
      show-recents = false;
      showhidden = true;
      tilesize = 30;
    };

    # macOS's own tiling and Stage Manager grab windows out from under
    # AeroSpace.
    WindowManager = {
      GloballyEnabled = false;
      EnableTilingByEdgeDrag = false;
      EnableTopTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTiledWindowMargins = false;
      StandardHideDesktopIcons = false;
      EnableStandardClickToShowDesktop = false;
    };

    controlcenter = {
      BatteryShowPercentage = true;
      Bluetooth = true;
      Sound = true;
      NowPlaying = false;
    };

    CustomUserPreferences = {
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };

      # Privacy & Security > Apple Advertising
      "com.apple.AdLib" = {
        allowApplePersonalizedAdvertising = false;
        allowIdentifierForAdvertising = false;
        forceLimitAdTracking = true;
      };

      # Analytics & Improvements. Booleans only: the *Version keys record which
      # consent sheet the choice belongs to (18 on macOS 26), and pinning an
      # older one re-triggers the consent prompt.
      "com.apple.SubmitDiagInfo" = {
        AutoSubmit = false;
        ThirdPartyDataSubmit = false;
      };

      # Improve Siri & Dictation. 2 = opted out, distinct from unset.
      "com.apple.assistant.support"."Siri Data Sharing Opt-In Status" = 2;

      # Stop sending search-field keystrokes to Apple.
      "com.apple.lookup.shared".LookupSuggestionsDisabled = true;
      "com.apple.Spotlight".suggestionsEnabled = false;

      # No com.apple.Safari: it is sandboxed, so `defaults` fails without Full
      # Disk Access, and that aborts the whole switch.
    };

    screencapture = {
      # screencapture neither expands ~ nor creates the directory.
      location = "/Users/${user}/Pictures/Screenshots";
      type = "png";
    };
  };

  system.activationScripts.extraActivation.text = lib.mkAfter ''
    # Machine-wide half of Analytics & Improvements. By hand because
    # CustomSystemPreferences leaves the domain unquoted, and this path has a
    # space.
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
