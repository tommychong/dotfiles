-- AI integrations. CodeCompanion is the primary chat/edit surface; it talks to
-- the Anthropic API directly (needs ANTHROPIC_API_KEY). If you prefer running
-- through the Claude Code CLI, use the `claude` command in a terminal split.

return {
  {
    "olimorris/codecompanion.nvim",
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
    keys = {
      { "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI: chat toggle" },
      { "<leader>aa", "<cmd>CodeCompanionActions<cr>",     desc = "AI: actions"     },
      { "<leader>ae", "<cmd>CodeCompanion /explain<cr>",   desc = "AI: explain",  mode = { "n", "v" } },
      { "<leader>af", "<cmd>CodeCompanion /fix<cr>",       desc = "AI: fix",      mode = { "n", "v" } },
      { "<leader>at", "<cmd>CodeCompanion /tests<cr>",     desc = "AI: tests",    mode = { "n", "v" } },
      { "<leader>ai", "<cmd>CodeCompanion<cr>",            desc = "AI: inline",   mode = { "n", "v" } },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      adapters = {
        anthropic = function()
          return require("codecompanion.adapters").extend("anthropic", {
            env = { api_key = "ANTHROPIC_API_KEY" },
            schema = { model = { default = "claude-sonnet-4-6" } },
          })
        end,
      },
      strategies = {
        chat    = { adapter = "anthropic" },
        inline  = { adapter = "anthropic" },
        agent   = { adapter = "anthropic" },
      },
      display = {
        chat = { window = { width = 0.4 } },
        diff = { provider = "default" },
      },
    },
  },

  -- Terminal popup for the Claude Code CLI. Toggles an nvim terminal
  -- running `claude` scoped to the current project root.
  {
    "akinsho/toggleterm.nvim",
    cmd = { "ToggleTerm", "TermExec" },
    keys = {
      { "<leader>tt", "<cmd>ToggleTerm direction=float<cr>", desc = "Terminal float" },
      {
        "<leader>aC",
        function()
          local Terminal = require("toggleterm.terminal").Terminal
          local claude = Terminal:new({
            cmd = "claude",
            direction = "float",
            float_opts = { border = "rounded" },
            hidden = true,
          })
          claude:toggle()
        end,
        desc = "AI: claude code CLI",
      },
    },
    opts = {
      size = function(term)
        if term.direction == "horizontal" then return 15
        elseif term.direction == "vertical" then return math.floor(vim.o.columns * 0.4)
        end
      end,
      shade_terminals = true,
    },
  },
}
