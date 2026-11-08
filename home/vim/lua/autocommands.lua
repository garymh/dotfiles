if InGui() == false and Nv12() then
  if Nv13() then
    -- 0.13: `msg.target` -> `msg.targets`; `msg.timeout` -> 'messagesopt'
    vim.opt.messagesopt:append("timeout:4000")
    require("vim._core.ui2").enable { enable = true, msg = { targets = "cmd" } }
  else
    require("vim._core.ui2").enable {
      enable = true,
      msg = {
        target = "cmd",
        timeout = 4000,
      },
    }
  end
end

-- restore the last cursor position (MiniMisc.setup_restore_cursor is not used:
-- mini loads on VeryLazy, after the files given on the command line are read)
local no_restore = { gitcommit = true, gitrebase = true }
vim.api.nvim_create_autocmd('BufReadPost', {
  group = Augroup("lastposition"),
  callback = function(args)
    if no_restore[vim.bo[args.buf].filetype] then return end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
      vim.cmd('normal! zz')
    end
  end,
})

-- http://www.lazyvim.org/configuration/general
-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  group = Augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+://") then return end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- auto-change cwd to the nearest project root of the current file, unless the
-- file is inside an ignored subtree (submodules, nested Makefiles, ...)
local ignore_roots = {
  vim.fn.expand('~/code/dotfiles'),
  vim.fn.expand('~/.config'),
}
local function is_ignored(path)
  for _, r in ipairs(ignore_roots) do
    if path == r or path:sub(1, #r + 1) == r .. '/' then return true end
  end
  return false
end
vim.api.nvim_create_autocmd('BufEnter', {
  group = Augroup("auto_root"),
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then return end
    local file = vim.api.nvim_buf_get_name(args.buf)
    if file == "" or is_ignored(file) then return end
    local root = vim.fs.root(args.buf, { '.git', 'Makefile' })
    if root and root ~= vim.fn.getcwd() then vim.cmd.cd(root) end
  end,
})
