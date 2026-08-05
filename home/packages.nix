{ pkgs, lib, ... }:

let
  isDarwin = pkgs.stdenv.isDarwin;
  isLinux = pkgs.stdenv.isLinux;
in
{
  # User-space packages (managed by home-manager)
  home.packages =
    with pkgs;
    [
      # CLI utilities
      ripgrep # Fast grep alternative
      fd # Fast find alternative
      bat # Cat with syntax highlighting
      eza # Modern ls replacement
      zoxide # Smart cd command
      jq # JSON processor
      gh # GitHub CLI
      wget # File downloader
      curl # URL transfer tool

      # Media and system info
      ffmpeg # Media processing
      htop # Process viewer
      imagemagick # Image processing
      gowall # Wallpaper palette converter

      # Modern CLI replacements
      dust # du with charts
      duf # df with readable output
      hyperfine # Command benchmarking
      tealdeer # Fast tldr pages
      glow # Markdown renderer

      # Development tools
      lazygit # Git TUI
      nodejs_24 # node/npm/npx — required by npx-launched MCP servers (context7)
    ]
    ++ lib.optionals isDarwin [ m-cli ];
}
