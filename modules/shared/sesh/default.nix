{ ... }:
{
  # A session manager for tmux. Instead of one session per kitty window, sesh
  # lists zoxide directories, existing tmux sessions and configured startups in
  # one fzf picker, and connects to (or creates) whichever you choose.
  #
  #   sesh connect $(sesh list | fzf)   from a shell
  #   prefix + s                         from inside tmux
  #
  # The tmux binding replaces the default `choose-tree -Zs` on `prefix s`, which
  # is a strict upgrade: same key, but it can also jump to directories that do
  # not have a session yet. kitty's cmd+s sends that prefix key, so it picks up
  # sesh automatically.
  programs.sesh = {
    enable = true;
    enableAlias = true; # `s` as a shorthand for `sesh connect`
    enableTmuxIntegration = true;
    tmuxKey = "s";
    icons = true;
  };

  # programs.fzf.tmux.enableShellIntegration is required by an assertion in
  # this module, but it changes fzf's widgets globally rather than only for
  # sesh, so it is set in modules/shared/fzf instead of reaching across from
  # here.
}
