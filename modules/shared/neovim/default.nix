{ config, pkgs, ... }:
{
  # lazy.nvim owns the colorscheme (plugins/colorscheme.lua). The nix port
  # would install a second copy of catppuccin-nvim and append its own
  # `require("catppuccin").setup{}` *after* require("config.lazy") — a second
  # setup call replaces the options from the first, silently discarding the
  # integrations configured in colorscheme.lua. Flavor still comes from nix,
  # via the vim.g globals set in initLua below.
  catppuccin.nvim.enable = false;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;
    withPython3 = false;
    withRuby = false;
    # Mason is disabled (plugins/lsp.lua), so every binary LazyVim expects has
    # to appear here or the server fails with "not executable" — silently, in
    # ~/.local/state/nvim/lsp.log rather than the UI.
    extraPackages = with pkgs; [
      # Lua
      lua-language-server
      stylua

      # Nix
      nixd
      statix # nvim-lint

      nixfmt

      # TypeScript / JS. vtsls, not typescript-language-server: the
      # lang.typescript extra sets vim.g.lazyvim_ts_lsp = "vtsls" and force
      # disables every other ts server, so ts_ls would never attach.
      vtsls
      nodejs
      eslint_d
      prettierd

      # Python
      pyright
      ruff
      black

      # Rust
      rust-analyzer
      rustfmt

      # C / Makefile (clangd)
      clang-tools

      # Data and docs formats pulled in by the json/yaml/markdown extras
      vscode-langservers-extracted # jsonls
      yaml-language-server
      marksman
      markdownlint-cli2 # nvim-lint

      taplo # TOML

      # Shell. LazyVim has no sh extra, so bashls is declared in
      # plugins/lsp.lua. shellcheck is not wired to nvim-lint: bashls shells
      # out to it directly for diagnostics when it is on PATH.
      bash-language-server
      shellcheck
      shfmt # conform's default sh formatter

      # Tools required by LazyVim and plugins
      tree-sitter

      # Render tools (snacks/render-markdown: PDF, LaTeX, Mermaid)
      ghostscript
      tectonic
      mermaid-cli
    ];

    # extraPackages is appended to PATH, so /usr/bin wins for any name macOS
    # also ships — clangd being the one that matters here, where Apple's build
    # is older than the pinned clang-tools. Prefixing makes the pin authoritative.
    extraWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      "${pkgs.clang-tools}/bin"
    ];
  };

  xdg.configFile."nvim/lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/modules/shared/neovim/config/lua";

  # The lua tree is an out-of-store symlink to this repo, so nix cannot write a
  # generated file into it. initLua is nix-generated, though, so the theme is
  # handed to lua through globals instead; plugins/colorscheme.lua reads them.
  programs.neovim.initLua = ''
    vim.g.catppuccin_flavour = "${config.theme.catppuccin.flavor}"

    require("config.lazy")
  '';
}
