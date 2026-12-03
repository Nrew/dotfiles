# Shared by environment.variables, which only reaches shells, and on Owl by
# launchd.user.envVariables, which reaches apps started from the Dock or
# Spotlight. Each variable is inert when its tool is absent.

{
  # consoledonottrack.com — a cross-tool convention, and the single most
  # useful one to set.
  DO_NOT_TRACK = "1";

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
