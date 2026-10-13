{ pkgs, ... }:
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;

    # `y` instead of `yazi`, so quitting cd's the shell to the last directory.
    shellWrapperName = "y";

    settings = {
      mgr = {
        show_hidden = true;
        sort_by = "natural";
        sort_dir_first = true;
        ratio = [
          1
          3
          4
        ];
        linemode = "size";
      };

      # Registers the git plugin as a fetcher so status shows in the file list.
      # Both patterns are needed: files and directories are fetched separately.
      # Sharing a group means only one of them runs per entry.
      plugin.prepend_fetchers =
        map
          (url: {
            inherit url;
            run = "git";
            group = "git";
          })
          [
            "*"
            "*/"
          ];
    };

    plugins = {
      # setup = true generates the require(...):setup() call. full-border is
      # driven from initLua instead because its border type is a lua constant,
      # which would not survive the attrset-to-lua conversion.
      full-border = pkgs.yaziPlugins.full-border;

      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
      };

      relative-motions = {
        package = pkgs.yaziPlugins.relative-motions;
        setup = true;
        settings = {
          show_numbers = "relative_absolute";
          show_motion = true;
        };
      };

      # Deliberately not jump-to-char: it wants `f`, which is yazi's
      # `filter --smart`, and relative-motions above already covers fast
      # vertical movement (3j, 5k).
      smart-enter = pkgs.yaziPlugins.smart-enter;
      chmod = pkgs.yaziPlugins.chmod;
      toggle-pane = pkgs.yaziPlugins.toggle-pane;
    };

    initLua = ''
      require("full-border"):setup({ type = ui.Border.ROUNDED })
    '';

    keymap.mgr.prepend_keymap = [
      {
        on = "l";
        run = "plugin smart-enter";
        desc = "Enter the directory, or open the file";
      }
      {
        on = [
          "c"
          "m"
        ];
        run = "plugin chmod";
        desc = "Chmod the selected files";
      }
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
        desc = "Maximize or restore the preview pane";
      }
    ];
  };
}
