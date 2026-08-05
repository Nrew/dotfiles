{ ... }:

# The styles below name catppuccin palette colors (mauve, sapphire, overlay1,
# ...), which exist because the auto-enabled catppuccin.starship port injects
# `palette = "catppuccin_<flavor>"` and the matching [palettes] table. If
# theme.colorScheme is ever switched away from catppuccin, autoEnable turns that
# port off and these names resolve to nothing — the prompt loses its colors
# rather than falling back. Any new scheme needs its own palette wired up here.
{
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      continuation_prompt = "[▸▹ ](overlay1)";

      format = ''
        ($nix_shell$container$fill$git_metrics
        )$cmd_duration$hostname$localip$shlvl$shell$env_var$jobs$sudo$username$character
      '';

      right_format = ''
        $singularity$kubernetes$directory$vcsh$fossil_branch$git_branch$git_commit$git_state$git_status$hg_branch$pijul_channel$docker_context$package$c$cmake$cobol$daml$dart$deno$dotnet$elixir$elm$erlang$fennel$golang$guix_shell$haskell$haxe$helm$java$julia$kotlin$gradle$lua$nim$nodejs$ocaml$opa$perl$php$pulumi$purescript$python$raku$rlang$red$ruby$rust$scala$solidity$swift$terraform$vlang$vagrant$zig$buf$conda$meson$spack$memory_usage$aws$gcloud$openstack$azure$crystal$custom$status$os$battery$time
      '';

      fill = {
        symbol = " ";
      };

      # Catppuccin's style guide assigns green to success and red to errors;
      # these were yellow and mauve, which read as "warning" and "keyword".
      # Lavender marks the active/normal vim mode, per its "active border" role.
      character = {
        format = "$symbol ";
        success_symbol = "[◎](bold italic green)";
        error_symbol = "[○](italic red)";
        vimcmd_symbol = "[■](italic lavender)";
        vimcmd_replace_one_symbol = "◌";
        vimcmd_replace_symbol = "□";
        vimcmd_visual_symbol = "▼";
      };

      env_var.VIMSHELL = {
        format = "[$env_value]($style)";
        style = "green italic";
      };

      sudo = {
        format = "[$symbol]($style)";
        style = "bold italic mauve";
        symbol = "⋈┈";
        disabled = false;
      };

      username = {
        style_user = "yellow bold italic";
        style_root = "mauve bold italic";
        format = "[⭘ $user]($style) ";
        disabled = false;
        show_always = false;
      };

      directory = {
        home_symbol = "⌂";
        truncation_length = 2;
        truncation_symbol = "□ ";
        read_only = " ◈";
        use_os_path_sep = true;
        style = "italic blue";
        format = "[$path]($style)[$read_only]($read_only_style)";
        repo_root_style = "bold blue";
        repo_root_format = "[$before_root_path]($before_repo_root_style)[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) [△](bold sapphire)";
      };

      cmd_duration = {
        min_time = 500;
        format = "[◄ $duration ](italic text)";
      };

      jobs = {
        format = "[$symbol$number]($style) ";
        style = "text";
        symbol = "[▶](blue italic)";
      };

      localip = {
        ssh_only = true;
        format = " ◯[$localipv4](bold pink)";
        disabled = false;
      };

      time = {
        disabled = false;
        format = "[ $time]($style)";
        time_format = "%R";
        utc_time_offset = "local";
        style = "italic overlay1";
      };

      battery = {
        format = "[ $percentage $symbol]($style)";
        full_symbol = "█";
        charging_symbol = "[↑](italic bold green)";
        discharging_symbol = "↓";
        unknown_symbol = "░";
        empty_symbol = "▃";
        display = [
          {
            threshold = 10;
            style = "italic bold red";
          }
          {
            threshold = 25;
            style = "italic dimmed mauve";
          }
        ];
      };

      git_branch = {
        format = " [$branch(:$remote_branch)]($style)";
        symbol = "[△](bold italic sapphire)";
        style = "italic sapphire";
        truncation_symbol = "⋯";
        truncation_length = 11;
        ignore_branches = [
          "main"
          "master"
        ];
        only_attached = true;
      };

      git_metrics = {
        format = "([▴$added]($added_style))([▿$deleted]($deleted_style))";
        added_style = "italic dimmed green";
        deleted_style = "italic dimmed red";
        ignore_submodules = true;
        disabled = false;
      };

      git_status = {
        style = "bold italic sapphire";
        format = "([⎪$ahead_behind$staged$modified$untracked$renamed$deleted$conflicted$stashed⎥]($style))";
        conflicted = "[◪◦](italic pink)";
        ahead = "[▴│[\${count}](bold text)│](italic green)";
        behind = "[▿│[\${count}](bold text)│](italic red)";
        diverged = "[◇ ▴┤[\${ahead_count}](regular text)│▿┤[\${behind_count}](regular text)│](italic pink)";
        untracked = "[◌◦](italic yellow)";
        stashed = "[◃◈](italic text)";
        modified = "[●◦](italic yellow)";
        staged = "[▪┤[$count](bold text)│](italic green)";
        renamed = "[◎◦](italic sapphire)";
        deleted = "[✕](italic red)";
      };

      deno = {
        format = " [deno](italic) [∫ $version](teal bold)";
        version_format = "\${raw}";
      };

      lua = {
        format = " [lua](italic) [\${symbol}\${version}]($style)";
        version_format = "\${raw}";
        symbol = "⨀ ";
        style = "bold blue";
      };

      nodejs = {
        format = " [node](italic) [◫ ($version)](bold green)";
        version_format = "\${raw}";
        detect_files = [
          "package-lock.json"
          "yarn.lock"
        ];
        detect_folders = [ "node_modules" ];
        detect_extensions = [ ];
      };

      python = {
        format = " [py](italic) [\${symbol}\${version}]($style)";
        symbol = "[⌉](bold sapphire)⌊ ";
        version_format = "\${raw}";
        style = "bold yellow";
      };

      ruby = {
        format = " [rb](italic) [\${symbol}\${version}]($style)";
        symbol = "◆ ";
        version_format = "\${raw}";
        style = "bold red";
      };

      rust = {
        format = " [rs](italic) [$symbol$version]($style)";
        symbol = "⊃ ";
        version_format = "\${raw}";
        style = "bold peach";
      };

      package = {
        format = " [pkg](italic dimmed) [$symbol$version]($style)";
        version_format = "\${raw}";
        symbol = "◨ ";
        style = "dimmed flamingo italic bold";
      };

      swift = {
        format = " [sw](italic) [\${symbol}\${version}]($style)";
        symbol = "◁ ";
        style = "bold maroon";
        version_format = "\${raw}";
      };

      aws = {
        disabled = true;
        format = " [aws](italic) [$symbol $profile $region]($style)";
        style = "bold blue";
        symbol = "▲ ";
      };

      # Everything below referenced $style without defining one, so these
      # rendered in starship's default ANSI rather than the palette. Each now
      # takes a distinct accent, which is also what spreads the prompt across
      # the full 14-colour range instead of recycling four of them.
      buf = {
        symbol = "■ ";
        style = "bold lavender";
        format = " [buf](italic) [$symbol $version $buf_version]($style)";
      };

      c = {
        symbol = "ℂ ";
        style = "bold sapphire";
        format = " [$symbol($version(-$name))]($style)";
      };

      conda = {
        symbol = "◯ ";
        style = "bold green";
        format = " conda [$symbol$environment]($style)";
      };

      dart = {
        symbol = "◁◅ ";
        style = "bold sky";
        format = " dart [$symbol($version )]($style)";
      };

      docker_context = {
        symbol = "◧ ";
        style = "bold blue";
        format = " docker [$symbol$context]($style)";
      };

      elixir = {
        symbol = "△ ";
        style = "bold mauve";
        format = " exs [$symbol $version OTP $otp_version ]($style)";
      };

      elm = {
        symbol = "◩ ";
        style = "bold teal";
        format = " elm [$symbol($version )]($style)";
      };

      golang = {
        symbol = "∩ ";
        style = "bold sky";
        format = " go [$symbol($version )]($style)";
      };

      haskell = {
        symbol = "❯λ ";
        style = "bold mauve";
        format = " hs [$symbol($version )]($style)";
      };

      java = {
        symbol = "∪ ";
        style = "bold maroon";
        format = " java [\${symbol}(\${version} )]($style)";
      };

      julia = {
        symbol = "◎ ";
        style = "bold mauve";
        format = " jl [$symbol($version )]($style)";
      };

      memory_usage = {
        symbol = "▪▫▪ ";
        style = "bold flamingo";
        format = " mem [\${ram}( \${swap})]($style)";
      };

      nim = {
        symbol = "▴▲▴ ";
        style = "bold yellow";
        format = " nim [$symbol($version )]($style)";
      };

      nix_shell = {
        style = "bold italic dimmed blue";
        symbol = "✶";
        format = "[$symbol nix⎪$state⎪]($style) [$name](italic overlay1)";
        impure_msg = "[⌽](bold dimmed red)";
        pure_msg = "[⌾](bold dimmed green)";
        unknown_msg = "[◌](bold dimmed yellow)";
      };

      spack = {
        symbol = "◇ ";
        style = "bold rosewater";
        format = " spack [$symbol$environment]($style)";
      };
    };
  };
}
