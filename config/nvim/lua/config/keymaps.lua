-- Keymaps are automatically loaded on the VeryLazy event
local map = vim.keymap.set

-- Better up/down (respect wrapped lines)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Window splits
map("n", "<leader>wv", "<cmd>vsplit<cr>", { desc = "Split vertical" })
map("n", "<leader>ws", "<cmd>split<cr>", { desc = "Split horizontal" })
map("n", "<leader>wc", "<cmd>close<cr>", { desc = "Close split" })
map("n", "<leader>wo", "<cmd>only<cr>", { desc = "Close other splits" })

-- Buffer navigation
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search" })

-- Better indenting (stay in visual mode)
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Move lines up/down
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Quickfix navigation
map("n", "[q", "<cmd>cprev<cr>", { desc = "Prev quickfix" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix" })

-- Yank to end of line (consistent with D and C)
map("n", "Y", "y$", { desc = "Yank to end of line" })

-- Keep cursor centered when scrolling
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Paste without losing register in visual mode
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- Quick save
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })

-- Telescope extras
map("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", { desc = "Recent files" })
map("n", "<leader>fw", "<cmd>Telescope grep_string<cr>", { desc = "Find word under cursor" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<cr>", { desc = "Find diagnostics" })
map("n", "<leader>gc", "<cmd>Telescope git_commits<cr>", { desc = "Git commits" })
map("n", "<leader>gf", "<cmd>Telescope git_status<cr>", { desc = "Git changed files" })

-- Claude Code: open in a tmux pane (right split)
map("n", "<leader>cc", function()
  local cwd = vim.fn.getcwd()
  vim.fn.system("tmux split-window -h -l 80 -c " .. vim.fn.shellescape(cwd) .. " 'claude'")
end, { desc = "Open Claude Code (tmux pane)" })

-- Claude Code: open in a tmux popup
map("n", "<leader>cC", function()
  local cwd = vim.fn.getcwd()
  vim.fn.system("tmux display-popup -E -w 85% -h 85% -d " .. vim.fn.shellescape(cwd) .. " 'claude'")
end, { desc = "Open Claude Code (tmux popup)" })

-- Claude Code: continue last conversation
map("n", "<leader>cR", function()
  local cwd = vim.fn.getcwd()
  vim.fn.system("tmux split-window -h -l 80 -c " .. vim.fn.shellescape(cwd) .. " 'claude --continue'")
end, { desc = "Continue Claude conversation" })

-- Select all
map("n", "<leader>a", "ggVG", { desc = "Select all" })

-- Delete without yanking
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

-- Quick quit
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>qa!<cr>", { desc = "Quit all (force)" })

-- Resize splits with arrows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Resize split up" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Resize split down" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Resize split left" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Resize split right" })

-- Terminal mode escape
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Replace word under cursor
map("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })

-- Open lazy plugin manager
map("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy plugin manager" })

-- Open mason
map("n", "<leader>M", "<cmd>Mason<cr>", { desc = "Mason LSP manager" })
