-- Escape insert mode quickly with "jk"
vim.keymap.set("i", "jk", "<Esc>", { noremap = true, silent = true })

-- Paste in visual mode without overwriting default register
vim.keymap.set("v", "<leader>p", [["_dP]])

-- Delete without yanking into register
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Yank to system clipboard
vim.keymap.set("v", "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [[gg"+yG]]) -- Yank entire file to system clipboard

-- Keep cursor centered when moving half-page up/down
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- Keep search results centered
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Jumplist back/forward, centered
vim.keymap.set("n", "<C-o>", "<C-o>zz", { desc = "Jump back (centered)" })
vim.keymap.set("n", "<C-i>", "<C-i>zz", { desc = "Jump forward (centered)" })

-- Buffers / jumplist cleanup
vim.keymap.set("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  local skipped = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted then
      if vim.bo[buf].modified then
        skipped = skipped + 1
      else
        vim.api.nvim_buf_delete(buf, {})
      end
    end
  end
  vim.cmd("clearjumps")
  vim.notify(skipped > 0 and ("Closed other buffers (kept " .. skipped .. " unsaved)") or "Closed other buffers")
end, { desc = "Close other buffers + clear jumps" })

-- Move selected lines up/down in visual mode
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Join lines but keep cursor in place
vim.keymap.set("n", "J", "mzJ`z")

-- Open netrw (or file explorer replacement)
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- Navigate quickfix list (global errors/warnings)
vim.keymap.set("n", "<C-j>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-k>", "<cmd>cprev<CR>zz")

-- Navigate location list (local errors/warnings)
vim.keymap.set("n", "<leader>ln", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>lp", "<cmd>lprev<CR>zz")

-- Toggle folds
vim.keymap.set("n", "<leader>z", "za", { desc = "Toggle fold" })
