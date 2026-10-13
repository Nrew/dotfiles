-- Format on save is LazyVim's job (toggle with vim.g.autoformat); it warns
-- and ignores conform's own format_on_save, so only formatters live here.
local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
  {
    "stevearc/conform.nvim",
    opts = {
      -- A plain list runs every formatter in turn; stop_after_first makes it
      -- "first available wins" instead.
      formatters_by_ft = {
        lua             = { "stylua" },
        nix             = { "nixfmt" },
        python          = { "ruff_format", "black", stop_after_first = true },
        typescript      = prettier,
        typescriptreact = prettier,
        javascript      = prettier,
        javascriptreact = prettier,
        rust            = { "rustfmt" },
        json            = prettier,
        jsonc           = prettier,
        yaml            = prettier,
        markdown        = prettier,
        ["markdown.mdx"] = prettier,
        css             = prettier,
        html            = prettier,
      },
    },
  },
}
