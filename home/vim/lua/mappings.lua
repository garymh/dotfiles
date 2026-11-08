-- neovim defaults reference:
-- https://docs.google.com/spreadsheets/d/1EJMLr_MPrYiO1TKJ2MjNkR-fA5Wgxa782-f0Wtdpz0w/

local noremap = { noremap = true }
local expr    = { expr = true }
local api     = vim.api
local cmd     = vim.cmd

-- helpers ---------------------------------------------------------------------

-- modified version of https://github.com/mhinz/vim-sayonara
local function gary_sayonara()
  if vim.bo.filetype == "help" then
    cmd.bd()
  elseif vim.wo.diff then
    cmd("windo diffoff | only")
  elseif api.nvim_win_get_config(0).zindex then
    api.nvim_win_close(0, false)
  else
    cmd.bdelete()
  end
end

-- gtfo (replaces justinmk/vim-gtfo): mirrors its macOS `open` invocations exactly.
-- Lowercase acts on the current file, uppercase on the cwd (`:pwd`).
local function gtfo(flags, target)
  return function() vim.system(vim.list_extend(vim.deepcopy(flags), { target() })) end
end

local function buffer_dir() return vim.fn.expand("%:p:h") end

-- `%:p` is empty for an unnamed buffer; upstream falls back to the directory.
local function buffer_file()
  local file = vim.fn.expand("%:p")
  return file ~= "" and file or vim.fn.getcwd()
end

local cwd = vim.fn.getcwd

-- editing ---------------------------------------------------------------------

s_nmap("dd", function()
  return api.nvim_get_current_line():match("^%s*$") and '"_dd' or "dd"
end, expr, "[smart] delete line")

s_nmap("S", "<CMD>keeppatterns substitute/\\s*\\%#\\s*/\\r/e <bar> normal! ==<CR>")
s_nmap("J", "mzJ`z:delmarks z<cr>")
s_nmap("<Del>", "ciW")
s_nmap("<BS>", "ciw")

s_nmap("gb", '"_d', "blackhole delete")
s_nmap("gB", '"_D', "blackhole delete linewise")
s_xmap("gb", '"_d', "blackhole delete")
s_xmap("gB", '"_D', "blackhole delete linewise")

-- keep the selection after shifting
s_vmap("<", "<gv")
s_vmap(">", ">gv")

s_vmap("@", "<CMD>norm@<CR>") -- run a register/macro over the selection

-- visual blocks
xmap("/", "<Esc>/\\%V") -- search within visual selection
s_xmap('I', function() return vim.fn.mode() == 'V' and '^<C-v>I' or 'I' end, expr, "block insert before")
s_xmap('A', function() return vim.fn.mode() == 'V' and '$<C-v>A' or 'A' end, expr, "block insert after")

-- motion ----------------------------------------------------------------------

-- stay on screen lines unless a count is given
s_nxmap('j', "v:count == 0 ? 'gj' : 'j'", expr)
s_nxmap('<Down>', "v:count == 0 ? 'gj' : 'j'", expr)
s_nxmap('k', "v:count == 0 ? 'gk' : 'k'", expr)
s_nxmap('<Up>', "v:count == 0 ? 'gk' : 'k'", expr)

s_nmap("H", "^")
s_nmap("L", "$")
s_vmap("H", "^")
s_vmap("L", "$")

s_nmap("{", function() BracketMotion("up", vim.v.count) end)
s_nmap("}", function() BracketMotion("down", vim.v.count) end)

s_nmap("gp", [['`[' . strpart(getregtype(), 0, 1) . '`]']], expr, "go to last paste")

-- keep the default jump list / tag jumps
-- ghostty sends 0x1f for ctrl-i: nvim hardcodes <C-i> == <Tab> internally
-- (neovim/neovim#14400), so <C-I> itself can't be mapped distinctly from <Tab>
s_nmap("<C-_>", "<C-I>", noremap)
s_nmap("<C-]>", "<C-]>", "check definition")

-- windows, buffers, tabs ------------------------------------------------------

s_nmap("Q", gary_sayonara)
s_nmap("<leader>=", cmd.sp, {}, "split window horizontally")
s_nmap("<leader>\\", cmd.vsp, {}, "split window vertically")
s_nmap("<leader>q", [[<C-W>q]], {}, "close window")
s_nmap("<tab>", "<c-w>W", "previous window")
s_nmap("<s-tab>", "<c-w>w", "next window")

-- folds -----------------------------------------------------------------------

s_nmap("zM", "zM:echo &foldlevel<CR>", noremap, "close all folds", "closing all folds")
s_nmap("zR", "zR:echo &foldlevel<CR>", noremap, "open all folds", "opening all folds")
s_nmap("zm", "zm:echo &foldlevel<CR>", noremap, "increase fold level", "increasing fold level")
s_nmap("zr", "zr:echo &foldlevel<CR>", noremap, "reduce fold level", "reducing fold level")
s_nmap(
  "<localleader>z",
  [[zMzvzz]],
  {},
  "reasonably fold things around you",
  "reasonably folding things around you"
)

-- clipboard -------------------------------------------------------------------

s_nmap("yp", "<CMD>let @+ = expand('%:p')<CR>", {}, "filepath", "yanked filepath to clipboard")
s_nmap("<leader>p", [["*p]], {}, "paste from clipboard")
s_nmap("<leader>P", [["*P]], {}, "paste above from clipboard")
s_vmap("<leader>y", [["*y]], {}, "copy to system clipboard", "copied to system clipboard")
s_vmap("<localleader>y", '"*y', {}, "copy to system clipboard", "copied to system clipboard")

-- search ----------------------------------------------------------------------

nmap(
  "<localleader>r",
  [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
  {},
  "pre-fill find and replace with word"
)
s_vmap("?!", [["gy<CMD>lua Google(vim.fn.getreg("g"), true)<CR>gv]], {}, "Feelin' lucky search selection")
s_vmap("??", [["gy<CMD>lua Google(vim.fn.getreg("g"), false)<CR>gv]], {}, "Google search selection")
s_vmap("<localleader><space>", [[:g/^$/d<CR>]], {}, "clear double blank lines", "clearing double blank lines")

-- files -----------------------------------------------------------------------

s_nmap("<space>n", [[<CMD>call feedkeys(":e " . expand("%:p:h") . "/")<CR>]], {}, "new file in directory")
s_nmap("<space>ev", function() cmd.e("~/.config/nvim/init.lua") end, {}, "edit init_lua")
s_nmap("<leader>ss", "<CMD>source %<CR>", {}, "source this file")
s_nmap("<leader>w", cmd.w, {}, "save")
s_nmap("<cr>", ':write!<CR>', "write")

-- terminal & finder -----------------------------------------------------------

s_nmap(
  "got",
  gtfo({ "open", "-a", "Ghostty" }, buffer_dir),
  "go to current file's directory in terminal"
)
s_nmap("goT", gtfo({ "open", "-a", "Ghostty" }, cwd), "go to current working directory in terminal")
s_nmap("gof", gtfo({ "open", "--reveal" }, buffer_file), "go to current file in Finder")
s_nmap("goF", gtfo({ "open" }, cwd), "go to current working directory in Finder")

-- command line ----------------------------------------------------------------

Alias("grc", "edit", "$MYGVIMRC")
Alias("rc", "edit", "$MYVIMRC")
Alias("fix", "lua", "vim.lsp.buf.code_action()")

nmap('q:', ':q<cr>', "quit")

cmd([[
  cabbr <expr> %% expand('%:p:h')
  inoreab ture true
  inoreab Fname <c-r>=expand("%:p")<cr>
  inoreab fname <c-r>=expand("%:t")<cr>
  inoreabbrev idate <C-R>=strftime("%b %d %Y %H:%M")<CR>
]])

-- insert mode -----------------------------------------------------------------

s_imap("<m-w>", "<c-u>")
s_imap("<m-p>", [[<C-r><C-o>"]])

-- placeholders ----------------------------------------------------------------

s_nmap("<s-cr>", ':echom "Placeholder S + R"<CR>')
s_nmap("<c-cr>", ':echom "Placeholder C + R"<CR>')

-- graveyard -------------------------------------------------------------------

-- find a way to switch back from insert mode in terminal
-- doesn't work in fzf
-- s_tmap("<tab><tab>", function()
--   if vim.bo.filetype ~= "fzf" then
--     "<C-\\><C-n>"
--   end
-- end,
-- "normal mode in terminal")

-- s_vmap("p", [["_dp]], noremap)
-- s_vmap("P", [["_dP]], noremap)

-- s_nmap("<TAB><TAB>", cmd.tabnew, {}, "new tab")
-- s_nmap("<TAB>n", cmd.tabnext, {}, "next tab")
-- s_nmap("<TAB>p", cmd.tabprevious, {}, "previous tab")
-- s_nmap("<localleader>T", "<c-w>T", {}, "move to new tab")
