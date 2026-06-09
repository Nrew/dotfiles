{ config, pkgs, ... }:
{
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
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.config/dotfiles/modules/shared/neovim/config/lua";

  programs.neovim.initLua = ''
    require("config.lazy")
  '';
}
