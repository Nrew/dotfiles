{ ... }:

{
  catppuccin.btop.enable = true;
  programs.btop = {
    enable = true;
    settings = {
      update_ms = 1000;
      proc_sorting = "cpu lazy";
      proc_tree = true;
      vim_keys = true;
      cpu_single_graph = false;
      mem_graphs = true;
      net_auto = true;
      show_disks = true;
    };
  };
}
