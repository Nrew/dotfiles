return {
  {
    "folke/snacks.nvim",
    opts = {
      statuscolumn = { enabled = true },
      -- No explorer winhighlight override: remapping Normal to a group that
      -- nothing defines blanks the explorer instead of theming it. The
      -- catppuccin snacks integration already colours it.
    },
  },
}
