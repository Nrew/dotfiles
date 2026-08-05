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
    extraPackages = with pkgs; [
      # Lua
      lua-language-server
      stylua

      # Nix
      nixd
      nixfmt

      # TypeScript / JS
      typescript-language-server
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

      # Tools required by LazyVim and plugins
      tree-sitter

      # Render tools (snacks/render-markdown: PDF, LaTeX, Mermaid)
      ghostscript
      tectonic
      mermaid-cli
    ];
  };

  xdg.configFile."nvim/lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/modules/shared/neovim/config/lua";

  # The lua tree is an out-of-store symlink to this repo, so nix cannot write a
  # generated file into it. initLua is nix-generated, though, so the theme is
  # handed to lua through globals instead; plugins/colorscheme.lua reads them.
  programs.neovim.initLua = ''
    vim.g.catppuccin_flavour = "${config.theme.catppuccin.flavor}"
    vim.g.catppuccin_accent = "${config.catppuccin.accent}"

    require("config.lazy")
  '';
}
