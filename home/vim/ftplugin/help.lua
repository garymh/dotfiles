vim.opt_local.list          = false
vim.opt_local.colorcolumn   = ""
vim.opt_local.concealcursor = "nc"
vim.opt_local.number        = false

-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "help",
--   callback = function()
--     vim.cmd("wincmd o")
--   end,
-- })

vim.keymap.set("n", "<cr>", "<c-]>", { buffer = true, noremap = true })
vim.keymap.set("n", "o", "<c-]>", { buffer = true, noremap = true })
vim.keymap.set("n", "<bs>", "<c-T>", { buffer = true, noremap = true })
