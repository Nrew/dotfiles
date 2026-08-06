return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "lua", "luadoc", "luap",
        "nix",
        "typescript", "tsx", "javascript", "jsdoc",
        "python",
        "rust",
        "c",
        -- No "jsonc": not a real parser, json handles it
        "json", "json5",
        "yaml",
        "toml",
        "markdown", "markdown_inline",
        "bash",
        "vim", "vimdoc",
        "regex",
        "query",
        "html", "css", "scss",
        "svelte", "vue",
        "latex",
        "diff",
        "git_config", "git_rebase", "gitcommit", "gitignore",
      },
    },
  },
}
