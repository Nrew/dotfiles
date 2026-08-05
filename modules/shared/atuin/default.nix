{ ... }:
{
  programs.atuin = {
    enable = true;
    enableZshIntegration = true;

    # Up-arrow stays bound to the prefix search set up in the zsh module;
    # ctrl-r is atuin's.
    flags = [ "--disable-up-arrow" ];

    settings = {
      # No account is configured, so keep it entirely local.
      auto_sync = false;
      update_check = false;

      style = "compact";
      inline_height = 20;
      show_preview = true;

      # Adds a workspace (git repo) filter mode to the set ctrl-r cycles
      # through with tab. filter_mode is left at "global" — the
      # filter_mode_shell_up_key_binding option only applies to the up-arrow
      # binding, which --disable-up-arrow removes.
      workspaces = true;

      # Commands not worth recording or worth actively not recording.
      history_filter = [
        "^ "
        "^password"
        "^export .*(TOKEN|SECRET|KEY)"
      ];
    };
  };
}
