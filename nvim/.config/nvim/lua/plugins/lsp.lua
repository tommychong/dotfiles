return {
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {
      ensure_installed = {
        -- formatters/linters (LSPs get installed via mason-lspconfig below)
        "stylua", "prettier", "black", "gofumpt",
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      local mr = require("mason-registry")
      for _, tool in ipairs(opts.ensure_installed or {}) do
        local ok, p = pcall(mr.get_package, tool)
        if ok and not p:is_installed() then p:install() end
      end
    end,
  },

  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "williamboman/mason-lspconfig.nvim" },
    config = function()
      local lspconfig = require("lspconfig")
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if ok_cmp then capabilities = cmp_nvim_lsp.default_capabilities(capabilities) end

      local on_attach = function(_, bufnr)
        local map = function(keys, fn, desc)
          vim.keymap.set("n", keys, fn, { buffer = bufnr, desc = "LSP: " .. desc })
        end
        map("gd", vim.lsp.buf.definition,      "Go to definition")
        map("gr", vim.lsp.buf.references,      "References")
        map("gi", vim.lsp.buf.implementation,  "Implementation")
        map("gt", vim.lsp.buf.type_definition, "Type definition")
        map("K",  vim.lsp.buf.hover,           "Hover")
        map("<leader>rn", vim.lsp.buf.rename,       "Rename")
        map("<leader>ca", vim.lsp.buf.code_action,  "Code action")
        map("<leader>f",  function() vim.lsp.buf.format({ async = true }) end, "Format")
      end

      local servers = {
        pyright      = {},
        ruff         = {},
        ts_ls        = {},
        eslint       = {},
        gopls        = {
          settings = { gopls = { gofumpt = true, staticcheck = true } },
        },
        rust_analyzer = {
          settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
        },
        lua_ls       = {
          settings = {
            Lua = {
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
              diagnostics = { globals = { "vim" } },
            },
          },
        },
        bashls       = {},
        jsonls       = {},
        yamlls       = {},
      }

      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(servers),
        automatic_installation = true,
      })

      for server, cfg in pairs(servers) do
        cfg.capabilities = vim.tbl_deep_extend("force", {}, capabilities, cfg.capabilities or {})
        cfg.on_attach    = on_attach
        lspconfig[server].setup(cfg)
      end

      vim.diagnostic.config({
        virtual_text = { spacing = 4, prefix = "●" },
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
      })
    end,
  },

  -- Formatter aggregator (so format-on-save isn't tied to LSP)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd   = { "ConformInfo" },
    opts  = {
      formatters_by_ft = {
        python     = { "ruff_format", "ruff_organize_imports" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        javascriptreact = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        go   = { "gofumpt" },
        rust = { "rustfmt" },
        lua  = { "stylua" },
      },
      format_on_save = { timeout_ms = 1000, lsp_fallback = true },
    },
  },
}
