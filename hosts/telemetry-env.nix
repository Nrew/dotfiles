# Telemetry opt-out environment, as a plain attrset so the same list can be
# applied through more than one mechanism.
#
# `environment.variables` alone is not enough: nix-darwin exports those from
# system.build.setEnvironment, which is sourced by /etc/zshrc and /etc/bashrc,
# so only shell sessions and their children see them. Anything launched from
# the Dock, Spotlight or a launchd agent gets none of it — hence hosts/owl also
# feeds this set to launchd.user.envVariables.
#
# Each variable is honoured by the tool named in its comment and is inert when
# that tool is absent, so this list can stay ahead of what is installed.
#
# Homebrew additionally gets its own copy via brew.env (hosts/owl), because
# `brew bundle` runs under sudo during activation and inherits neither of the
# above.

{
  # consoledonottrack.com — a cross-tool convention, and the single most
  # useful one to set.
  DO_NOT_TRACK = "1";

  HOMEBREW_NO_ANALYTICS = "1";

  # Node/web toolchains, the worst offenders for phoning home.
  NEXT_TELEMETRY_DISABLED = "1";
  NUXT_TELEMETRY_DISABLED = "1";
  GATSBY_TELEMETRY_DISABLED = "1";
  ASTRO_TELEMETRY_DISABLED = "1";
  NG_CLI_ANALYTICS = "false";

  # npm/yarn postinstall funding and ad banners.
  DISABLE_OPENCOLLECTIVE = "1";
  ADBLOCK = "1";

  # .NET and PowerShell, should either ever be installed.
  DOTNET_CLI_TELEMETRY_OPTOUT = "1";
  POWERSHELL_TELEMETRY_OPTOUT = "1";

  # HashiCorp tools' update/version check ("checkpoint") service.
  CHECKPOINT_DISABLE = "1";
}
