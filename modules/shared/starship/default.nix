{ ... }:

# Colour names resolve through the palette table the auto-enabled
# catppuccin.starship port injects, so they follow `theme.flavor`.
let
  language = symbol: {
    inherit symbol;
    format = "[$symbol$version]($style) ";
    version_format = "\${major}.\${minor}";
    style = "overlay1";
  };
in
{
  programs.starship = {
    enable = true;
    settings = {
      continuation_prompt = "[∙](overlay0) ";

      format = ''
        $username$hostname$directory$git_branch$git_commit$git_state$git_status$jj_bookmark$jj_status$fill$c$golang$java$lua$nodejs$python$rust$swift$nix_shell$jobs$status$cmd_duration
        $env_var$character
      '';

      fill.symbol = " ";

      character = {
        success_symbol = "[❯](bold mauve)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold green)";
        vimcmd_replace_one_symbol = "[❮](bold peach)";
        vimcmd_replace_symbol = "[❮](bold peach)";
        vimcmd_visual_symbol = "[❮](bold lavender)";
      };

      username = {
        style_user = "yellow";
        style_root = "bold red";
        format = "[$user]($style) ";
      };

      hostname = {
        ssh_symbol = "󰌘 ";
        style = "yellow";
        format = "[$ssh_symbol$hostname]($style) ";
      };

      directory = {
        truncation_length = 3;
        truncation_symbol = "";
        read_only = " 󰌾";
        read_only_style = "red";
        style = "bold mauve";
        repo_root_style = "bold mauve";
        before_repo_root_style = "overlay1";
        format = "[$path]($style)[$read_only]($read_only_style) ";
        repo_root_format = "[$before_root_path]($before_repo_root_style)[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        symbol = " ";
        style = "subtext0";
        format = "[$symbol$branch]($style) ";
      };

      git_commit = {
        style = "subtext0";
        format = "[$hash$tag]($style) ";
      };

      git_state = {
        style = "yellow";
        format = "[$state( $progress_current/$progress_total)]($style) ";
      };

      # Symbols only, no counts.
      git_status = {
        format = "([$conflicted$deleted$renamed$modified$staged$untracked](peach)[$ahead_behind$stashed](sky) )";
        conflicted = "=";
        deleted = "✘";
        renamed = "»";
        modified = "!";
        staged = "+";
        untracked = "?";
        ahead = "⇡";
        behind = "⇣";
        diverged = "⇕";
        stashed = "≡";
      };

      jj_bookmark = {
        style = "subtext0";
        format = "[$symbol$bookmark$diverged]($style) ";
      };

      # Same symbols-only look as git_status.
      jj_status = {
        style = "peach";
        format = "([$all]($style) )";
        # jj's working copy is usually undescribed, so this would always show.
        description_empty = "";
      };

      c = language " ";
      golang = language " ";
      java = language " ";
      lua = language " ";
      nodejs = language " ";
      python = language " ";
      rust = language " ";
      swift = language " ";

      nix_shell = {
        style = "blue";
        format = "[ nix]($style) ";
      };

      jobs = {
        symbol = "✦";
        style = "blue";
        format = "[$symbol$number]($style) ";
      };

      # Only shown when the last command failed.
      status = {
        disabled = false;
        style = "red";
        format = "[$status]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "yellow";
        format = "[$duration]($style)";
      };

      env_var.VIMSHELL = {
        style = "green";
        format = "[$env_value]($style) ";
      };
    };
  };
}
