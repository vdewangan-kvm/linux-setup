 -- -- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- Customize Mason

---@type LazySpec
return {
  -- use mason-tool-installer for automatically installing Mason packages
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    -- overrides `require("mason-tool-installer").setup(...)`
    opts = {
      -- Make sure to use the names found in `:Mason`
      ensure_installed = {
        -- Language Servers
        "lua-language-server",
        "pyright",
        "ruff", -- for python
        "gopls", -- for go
        "rust-analyzer", -- for rust

        -- Linters & Formatters
        "stylua", -- for lua
        "prettier", -- for json, yaml, markdown, etc.
        "golangci-lint", -- for go
        "goimports", -- for go

        -- Debuggers
        "debugpy", -- for python

        -- Other
        "tree-sitter-cli",
      },
    },
  },
}
