{ ... }:
{
  programs.bat = {
    enable = true;
    config = {
      # nix-darwin's PAGER (less -R) would otherwise drop -F.
      pager = "less -FR";
      style = "plain";
    };
  };

  # `--style=plain` is already the configured default above, so the alias is
  # just the substitution.
  home.shellAliases.cat = "bat";

  # bat as the man pager: col strips the overstrike backspaces groff emits,
  # then bat's `man` syntax colors the headings and flags.
  home.sessionVariables = {
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    MANWIDTH = "80";
  };
}
