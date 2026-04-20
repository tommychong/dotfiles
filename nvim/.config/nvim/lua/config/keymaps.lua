local map = vim.keymap.set

-- clear search highlight
map("n", "<Space>", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search" })

-- window navigation (preserved from old vimrc)
map("n", "<C-h>", "<C-w>h", { desc = "Window left"  })
map("n", "<C-j>", "<C-w>j", { desc = "Window down"  })
map("n", "<C-k>", "<C-w>k", { desc = "Window up"    })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- half-page jumps (preserved from old vimrc's S-j / S-k)
map("n", "<S-j>", "<C-d>zz", { desc = "Half page down" })
map("n", "<S-k>", "<C-u>zz", { desc = "Half page up"   })

-- keep cursor centered when jumping search results
map("n", "n",  "nzzzv")
map("n", "N",  "Nzzzv")

-- save/quit
map("n", "<leader>w", "<cmd>write<cr>",  { desc = "Save"      })
map("n", "<leader>q", "<cmd>quit<cr>",   { desc = "Quit"      })
map("n", "<leader>x", "<cmd>xa<cr>",     { desc = "Save & quit all" })

-- buffers
map("n", "<S-h>",      "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>",      "<cmd>bnext<cr>",     { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>",   { desc = "Delete buffer" })

-- move lines
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move line down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move line up"   })

-- keep paste register when pasting over selection
map("x", "p", '"_dP')

-- better indent in visual
map("v", "<", "<gv")
map("v", ">", ">gv")

-- terminal
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- diagnostics
map("n", "[d", function() vim.diagnostic.goto_prev() end, { desc = "Prev diagnostic" })
map("n", "]d", function() vim.diagnostic.goto_next() end, { desc = "Next diagnostic" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- quick config edit
map("n", "<leader>cv", function() vim.cmd("edit " .. vim.fn.stdpath("config") .. "/init.lua") end,
    { desc = "Edit nvim config" })
