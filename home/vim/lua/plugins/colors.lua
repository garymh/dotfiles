local M = {
  "rose-pine/neovim",
  name     = "rose-pine",
  lazy     = false,
  priority = 1000
}

-- alternatives: 'vague-theme/vague.nvim',

-- registered in `init` (before any colorscheme loads) so the overrides also apply
-- to the startup colorscheme, and re-apply after any later :colorscheme
function M.init()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = Augroup("colorscheme_overrides"),
    callback = function()
      -- consistent git colors for my sanity
      vim.api.nvim_set_hl(0, "GitSignsAdd", { fg = "#608b4e" })
      vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#dcdcaa" })
      vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#d16969" })
      vim.api.nvim_set_hl(0, "YankyYanked", { fg = "#FFFFFF", bg = "#FF9509" })
    end,
  })
end

function M.config()
  require("rose-pine").setup({
    variant                          = "auto", -- auto, main, moon, or dawn
    dark_variant                     = "moon", -- main, moon, or dawn
    dim_inactive_windows             = true,
    extend_background_behind_borders = true,

    styles                           = {
      bold         = true,
      italic       = true,
      transparency = true,
    },

  })
  vim.cmd("colorscheme rose-pine")
end

return M
