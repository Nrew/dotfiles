{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # CLI utilities
    jq
    wget
    curl

    # Media
    ffmpeg
    imagemagick
    gowall # wallpaper palette converter

    # Modern CLI replacements
    dust
    duf
    hyperfine
    glow

    # npx-launched MCP servers (context7) need node on PATH.
    nodejs_24
  ];
}
