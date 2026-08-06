return {
  -- Mason is disabled — all LSP binaries come from nix extraPackages
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "WhoIsSethDaniel/mason-tool-installer.nvim", enabled = false },

  -- Servers not listed here still load from LazyVim's language extras; this
  -- only covers the ones the extras do not set up, plus opt-outs.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {},
        nixd = {},
        pyright = {},

        -- No lang.sh extra exists in LazyVim, so bash is set up here.
        -- Diagnostics come from shellcheck, which bashls invokes itself.
        bashls = {},

        -- The lang.nix extra enables nil_ls, which would attach alongside
        -- nixd. Two nix servers on one buffer duplicate every diagnostic, so
        -- keep nixd and drop this one rather than installing `nil`.
        nil_ls = { enabled = false },

        -- Deliberately absent, all owned by a language extra: ts_ls
        -- (lang.typescript force-disables it for vtsls), rust_analyzer
        -- (lang.rust hands rust to rustaceanvim), and clangd (lang.clangd
        -- adds clangd_extensions and <leader>ch source/header switching).
      },
    },
  },
}
