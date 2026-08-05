{ ... }:
{
  programs.ripgrep = {
    enable = true;

    # Written to a ripgreprc that RIPGREP_CONFIG_PATH points at, so these apply
    # to every rg invocation including the ones fzf and neovim make.
    arguments = [
      "--smart-case"
      "--hidden"
      "--glob=!.git/*"
      "--glob=!node_modules/*"
      "--glob=!result"
      "--max-columns=200"
      "--max-columns-preview"
    ];
  };
}
