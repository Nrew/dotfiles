{ ... }:

{
  programs.btop = {
    enable = true;
    settings = {
      update_ms = 1000;
      proc_tree = true;
      vim_keys = true;

      # Let kitty's background (theme.opacity.terminal) show through instead of
      # btop painting its own opaque base over it.
      theme_background = false;
    };
  };
}
