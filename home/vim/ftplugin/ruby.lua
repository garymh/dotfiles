-- vim.opt_local.colorcolumn    = 81
vim.g.ruby_minlines          = 100
vim.g.ruby_no_expensive      = 1
vim.b.deleft_closing_pattern = '^\\s*end\\>'
vim.opt_local.formatoptions:remove({ "c", "r", "o" })

local buf = { buffer = true }

s_nmap("<m-p>", "Obinding.irb<ESC>j0", buf, "Add a irb", "Adding a irb")
s_nmap("<localleader>pp", "Obinding.irb<ESC>j0", buf, "Add a irb", "Adding a irb")
s_nmap("<localleader>pc", "<CMD>g/binding.irb/norm gcc<CR>", buf, "Toggle commenting in all prys",
  "Toggling commenting in all prys")
s_nmap("<localleader>pd", "<CMD>g/binding.irb/d<CR>", buf, "Delete all prys", "Deleting all prys")

-- vim-test (lua/plugins/vim-test.lua loads it on ft=ruby); buffer-local so the
-- go.nvim test maps in ftplugin/go.lua can share the same keys
s_nmap("<leader>tt", "<CMD>TestNearest<CR>", buf, "Test nearest")
s_nmap("<leader>tl", "<CMD>TestLast<CR>", buf, "Test last")
s_nmap("<leader>tv", "<CMD>TestVisit<CR>", buf, "Test visit")
s_nmap("<leader>tf", "<CMD>TestFile<CR>", buf, "Test file")
