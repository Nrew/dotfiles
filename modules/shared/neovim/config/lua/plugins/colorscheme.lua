-- Flavor comes from nix (see modules/shared/neovim/default.nix), so
-- `theme.flavor` stays the single switch for the whole desktop.
local flavour = vim.g.catppuccin_flavour or "mocha"

return {
  -- LazyVim's default colorscheme, installed alongside catppuccin otherwise.
  { "folke/tokyonight.nvim", enabled = false },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin",
    },
  },

  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = flavour,
      background = { light = "latte", dark = flavour },
      integrations = {
        blink_cmp = true,
        gitsigns = true,
        lsp_trouble = true,
        mason = false,
        native_lsp = { enabled = true },
        noice = true,
        notify = true,
        snacks = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },
}
