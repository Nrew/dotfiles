-- Set leader keys before lazy loads anything
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit...", "ErrorMsg" },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    -- LazyVim base distribution
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },

    -- Language extras (LSP config, treesitter, formatter wiring per language).
    -- Each expects its tooling on PATH; Mason is disabled, so anything added
    -- here also needs its binaries in modules/shared/neovim/default.nix.
    { import = "lazyvim.plugins.extras.lang.typescript" },
    { import = "lazyvim.plugins.extras.lang.python" },
    { import = "lazyvim.plugins.extras.lang.rust" },
    { import = "lazyvim.plugins.extras.lang.clangd" },
    { import = "lazyvim.plugins.extras.lang.nix" },
    { import = "lazyvim.plugins.extras.lang.json" },
    { import = "lazyvim.plugins.extras.lang.yaml" },
    { import = "lazyvim.plugins.extras.lang.markdown" },
    { import = "lazyvim.plugins.extras.lang.toml" },

    -- eslint's language server, run against each project's own eslint
    -- config; also applies its fixes on save after the main formatter.
    { import = "lazyvim.plugins.extras.linting.eslint" },

    -- Local overrides (colorscheme, formatting, lsp, markdown, tmux, treesitter)
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
    version = false,
  },
  install = { colorscheme = { "catppuccin", "habamax" } },
  -- Committed next to this config (path handed in from nix, like the theme
  -- flavor) so every host installs the same plugin commits instead of that
  -- day's HEADs. Falls back to lazy's default location when the global is
  -- unset — a nil key in this table simply leaves the default in place.
  lockfile = vim.g.lazy_lockfile,
  checker = {
    enabled = true,
    notify = false,
  },
  rocks = {
    -- luarocks support off entirely: hererocks would try to compile Lua 5.1
    -- from source, and no plugin in this spec needs rocks. Disabling only
    -- hererocks leaves two checkhealth warnings behind.
    enabled = false,
  },
  performance = {
    rtp = {
      -- CRITICAL for nix: keep nix-installed packages on the runtime path
      reset_packpath = false,
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
