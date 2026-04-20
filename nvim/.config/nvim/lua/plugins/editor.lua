return {
  -- Fuzzy finder (replaces ctrlp + ack.vim)
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<C-p>",      "<cmd>Telescope find_files<cr>",  desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>",  desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>",   desc = "Live grep"  },
      { "<leader>fb", "<cmd>Telescope buffers<cr>",     desc = "Buffers"    },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>",   desc = "Help tags"  },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>",    desc = "Recent"     },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Symbols" },
      { "<leader>/",  "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Fuzzy in buffer" },
    },
    opts = {
      defaults = {
        path_display = { "truncate" },
        file_ignore_patterns = { "%.git/", "node_modules/", "%.venv/", "target/", "dist/" },
      },
    },
    config = function(_, opts)
      local ts = require("telescope")
      ts.setup(opts)
      pcall(ts.load_extension, "fzf")
    end,
  },

  -- File tree (replaces NERDTree)
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile" },
    keys = {
      { "<C-n>",      "<cmd>NvimTreeFindFileToggle<cr>", desc = "File tree (current)" },
      { "<leader>e",  "<cmd>NvimTreeToggle<cr>",         desc = "File tree" },
    },
    opts = {
      view = { width = 36 },
      renderer = { group_empty = true },
      filters = { dotfiles = false, git_ignored = false },
      actions = { open_file = { quit_on_open = true } },
    },
  },

  -- Treesitter (modern replacement for syntax highlighting/indent)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      ensure_installed = {
        "bash", "c", "css", "diff", "dockerfile", "go", "gomod", "gosum",
        "html", "javascript", "json", "jsonc", "lua", "luadoc", "markdown",
        "markdown_inline", "python", "query", "regex", "rust", "toml", "tsx",
        "typescript", "vim", "vimdoc", "yaml",
      },
      highlight = { enable = true },
      indent    = { enable = true },
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection    = "<C-Space>",
          node_incremental  = "<C-Space>",
          node_decremental  = "<bs>",
          scope_incremental = "<tab>",
        },
      },
    },
    config = function(_, opts) require("nvim-treesitter.configs").setup(opts) end,
  },

  -- Surround, comment, autopairs — small quality-of-life set
  { "kylechui/nvim-surround", event = "VeryLazy", opts = {} },
  { "numToStr/Comment.nvim",  event = "VeryLazy", opts = {} },
  { "windwp/nvim-autopairs",  event = "InsertEnter", opts = {} },

  -- Better vim.ui.* and notifications
  {
    "rcarriga/nvim-notify",
    event = "VeryLazy",
    config = function()
      vim.notify = require("notify")
    end,
  },
}
