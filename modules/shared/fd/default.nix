{ ... }:
{
  programs.fd = {
    enable = true;
    hidden = true;

    # A global ignore file, so it also covers fd run by fzf and neovim.
    ignores = [ ".git" ]; # also the .git files of worktrees and submodules
  };
}
