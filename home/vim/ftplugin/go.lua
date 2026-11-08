vim.opt_local.tabstop = 3

-- go.nvim commands (the plugin loads on ft=go); buffer-local so they don't
-- clobber the vim-test maps set up for ruby in ftplugin/ruby.lua
local buf = { buffer = true }

s_nmap("<localleader>gi", vim.cmd.GoIfErr, buf, "GO: make an if err")
s_nmap("<localleader>i", vim.cmd.GoIfErr, buf, "Go IfErr")
s_nmap("<leader>tt", "<CMD>GoTestFunc -v -F<CR>", buf, "Test nearest")
s_nmap("<leader>tp", "<CMD>GoTestPkg -v -F --fail-fast --shuffle=on<CR>", buf, "Test package")
s_nmap("<leader>T", "<CMD>GoTestFile -v -F --fail-fast --shuffle=on<CR>", buf, "Test file")
s_nmap("<leader>ts", "<CMD>GoTestFunc -s -F -v<CR>", buf, "Test visit")
s_nmap("<localleader>c", function() require("go.comment").gen() end, buf, "Function comment")
s_nmap("grR", "<CMD>GoRename<CR>", buf, "GoRename")
s_nmap("<m-cr>", vim.cmd.GoRun, buf, "GoRun")
