{ pkgs, ... }:
let
  name = "Nrew";
  email = "andrew.sayegh29@gmail.com";

  prettyLog = "log --graph --abbrev-commit --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'";
in
{

  # ────────────────────────────────────────────────────────────────
  # Core Git Package and Extensions
  # ────────────────────────────────────────────────────────────────
  home.packages = with pkgs; [
    git-absorb # automatically absorb staged changes into previous commits
    git-revise # rewrite git commit history
    git-branchless # streamlined workflow for stacked changes
  ];

  # ────────────────────────────────────────────────────────────────
  # Diff & Merge Tools Configuration
  # ────────────────────────────────────────────────────────────────
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      diff-so-fancy = true;
      navigate = true;
      side-by-side = true;
      line-numbers = true;
    };
  };

  # ────────────────────────────────────────────────────────────────
  # Git TUI and GitHub CLI
  # ────────────────────────────────────────────────────────────────

  # As a module rather than a bare package: catppuccin.lazygit gates on
  # programs.lazygit.enable, so the theme only applies this way.
  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        showRandomTip = false;
        nerdFontsVersion = "3";
      };
      # `pagers` (a list), not the old `paging` mapping. lazygit migrates the
      # old key on startup and writes the result back to its config file — which
      # home-manager symlinks read-only into the nix store, so the write fails
      # and lazygit refuses to start:
      #   "While attempting to write back migrated user config ... permission denied"
      #
      # No --dark: the theme comes from the catppuccin-<flavor> delta feature in
      # gitconfig, so hardcoding it here would survive a flavor switch.
      git.pagers = [
        {
          colorArg = "always";
          pager = "delta --paging=never";
        }
      ];
      promptToReturnFromSubprocess = false;
    };
  };

  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      aliases = {
        co = "pr checkout";
        pv = "pr view";
      };
    };
    # Lets git authenticate to github over https using the gh token instead of
    # a separately configured credential store.
    gitCredentialHelper.enable = true;
  };

  # A PR/issue dashboard on top of gh, run with `gh dash`. Sections are the
  # queries it opens with; these cover work waiting on you before work you
  # started. catppuccin.gh-dash (auto-enabled) supplies the theme.
  programs.gh-dash = {
    enable = true;
    settings = {
      prSections = [
        {
          title = "needs my review";
          filters = "is:open review-requested:@me";
        }
        {
          title = "mine";
          filters = "is:open author:@me";
        }
        {
          title = "involved";
          filters = "is:open involves:@me -author:@me";
        }
      ];
      issuesSections = [
        {
          title = "assigned";
          filters = "is:open assignee:@me";
        }
        {
          title = "mine";
          filters = "is:open author:@me";
        }
      ];
      defaults.preview.open = true;
    };
  };

  programs.difftastic = {
    enable = true;
    jujutsu.enable = true;
  };

  programs.jujutsu = {
    enable = true;
    settings.user = { inherit name email; };
  };

  programs.git = {
    enable = true;

    # ────────────────────────────────────────────────────────────────
    # Git LFS Configuration
    # ────────────────────────────────────────────────────────────────
    lfs.enable = true;

    # ────────────────────────────────────────────────────────────────
    # Core Git Configuration
    # ────────────────────────────────────────────────────────────────
    settings = {
      user = { inherit name email; };

      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;
      branch.sort = "-committerdate";

      # Core settings
      core = {
        whitespace = "trailing-space,space-before-tab";
        autocrlf = "input";
      };

      help.autocorrect = "prompt";

      # Diff and merge settings
      diff.colorMoved = "default";

      # `git difftool` for syntax-aware diffs. Set by hand: home-manager's
      # difftastic git integration cannot coexist with delta's.
      diff.tool = "difftastic";
      difftool = {
        prompt = false;
        difftastic.cmd = ''${pkgs.difftastic}/bin/difft "$LOCAL" "$REMOTE"'';
      };
      merge.conflictstyle = "zdiff3";

      # Rebase configuration
      rebase = {
        autosquash = true;
        autostash = true;
      };

      # Remote URL shortcuts
      url."git@github.com:".insteadOf = "gh:";

      # ────────────────────────────────────────────────────────────────
      # Git Aliases
      # ────────────────────────────────────────────────────────────────
      alias = {
        # Basic operations
        br = "branch";
        ci = "commit";
        co = "checkout";
        st = "status -sb";

        # Diff operations
        df = "diff";
        dc = "diff --cached";

        # Log viewing
        lg = prettyLog;
        lga = "${prettyLog} --all";
        ls = "log --pretty=format:'%C(yellow)%h%Cred%d %Creset%s%Cblue [%cn]' --decorate";

        # Branch management
        bb = "branch -v";
        bd = "branch -d";
        bdd = "branch -D";

        # Commit operations
        amend = "commit --amend -C HEAD";
        undo = "reset HEAD~1 --mixed";
        unstage = "reset HEAD --";

        # Stash operations
        sa = "stash apply";
        sl = "stash list";
        sp = "stash pop";
        ss = "stash push";

        # Utility
        aliases = "!git config --get-regexp '^alias\\.' | sed 's/alias\\.\\([^ ]*\\) \\(.*\\)/\\1\\\t => \\2/' | sort";
        find = "!git ls-files | grep -i";
        ign = "ls-files -o -i --exclude-standard";
        who = "shortlog -s --";
      };
    };

    # ────────────────────────────────────────────────────────────────
    # Git Ignore Patterns
    # ────────────────────────────────────────────────────────────────
    ignores = [
      # Version control
      ".git/"

      # Build outputs
      "dist/"
      "build/"
      "*.egg-info/"
      "result"
      "result-*"

      # Development environments
      ".env"
      ".venv"
      "env/"
      "venv/"
      "__pycache__/"
      "node_modules/"
      ".npm/"
      ".yarn/"

      # Logs and databases
      "*.log"
      "*.sqlite"
      ".coverage"
      ".coverage.*"
      "coverage.xml"
      "nosetests.xml"

      # OS generated files
      ".DS_Store"
      ".Spotlight-V100"
      ".Trashes"
      "Thumbs.db"

      # Temporary files
      "*~"
      "*.swp"
      "*.swo"
      ".cache"
    ];
  };
}
