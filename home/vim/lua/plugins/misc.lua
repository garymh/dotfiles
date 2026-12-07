s_nmap("<space>l", vim.cmd.Lazy, {}, "Lazy plugins")

HighlightDuration = 300

return {
  -- ./blink-cmp.lua

  -- ./colors.lua

  -- ./conform.lua

  -- ./debugprint.lua

  -- ./flash.lua

  -- ./fzflua.lua

  -- ./gitsigns.lua

  -- ./golang.lua

  -- ./gui.lua

  -- ./heirline.lua

  -- ./markdown.lua

  -- ./mason_lsp.lua

  -- ./mini.lua

  -- ./other.lua

  -- ./sideways.lua

  -- ./snacks.lua

  -- ./splitjoin.lua

  -- ./surround.lua

  -- ./switch.lua

  -- ./treesitter-like.lua

  -- ./vim-test.lua

  -- ./whichkey.lua

  {
    "ghostty",
    dir   = "/Applications/Ghostty.app/Contents/Resources/vim/vimfiles/",
    event = {
      "BufReadPre */ghostty/config",
      "BufNewFile */ghostty/config",
      "BufReadPre */home/ghostty",
      "BufNewFile */home/ghostty",
    },
  },

  {
    "kevinhwang91/nvim-fundo",
    event = { "BufReadPre" },
    dependencies = "kevinhwang91/promise-async",
    build = function()
      require("fundo").install()
    end,
    opts = {},
  },

  {
    "azabiong/vim-highlighter",
    init = function()
      -- settings
    end,
  },

  {
    "iamyoki/buffer-reopen.nvim",
    keys   = {
      { "<space><space>", "<CMD>BufferHistory reopen<CR>", desc = "undo close last buffer" },
    },
    cmd    = { "BufferHistory" },
    config = function()
      require("buffer-reopen").setup()

      vim.keymap.del({ "n" }, "<leader>bt")
      vim.keymap.del({ "n" }, "<C-S-t>")
    end,
  },

  {
    "duqcyxwd/stringbreaker.nvim",
    enabled = false,
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("string-breaker").setup()
    end,
  },

  {
    "gbprod/substitute.nvim",
    keys = {
      {
        "s",
        function()
          require("substitute").operator()
        end,
        desc    = "sub operator",
        noremap = true,
        mode    = "n",
      },
      {
        "_",
        function()
          require("substitute").line()
        end,
        desc    = "sub line",
        noremap = true,
        mode    = "n",
      },
      {
        "s",
        function()
          require("substitute").visual()
        end,
        desc    = "sub visual",
        noremap = true,
        mode    = "x",
      },
      --
      -- { "sx",  function() require("substitute.exchange").operator() end, desc = "substitute exchange", noremap = true, mode = "n", },
      -- { "sxx", function() require("substitute.exchange").line() end,     desc = "substitute line",     noremap = true, mode = "n", },
      -- { "sxc", function() require("substitute.exchange").cancel() end,   desc = "substitute cancel",   noremap = true, mode = "n", },
      -- { "X",   function() require("substitute.exchange").visual() end,   desc = "substitute visual",   noremap = true, mode = "x", },
    },
    config = function()
      require("substitute").setup({
        on_substitute = require("yanky.integration").substitute(),
      })
    end,
  },

  { "jparise/vim-graphql", ft = "graphql" },

  {
    "andymass/vim-matchup",
    event = "BufReadPost",
    init = function()
      vim.g.matchup_matchparen_offscreen = { method = "popup" }
      vim.g.matchup_matchparen_nomode    = "i"
    end,
  },

  {
    "folke/noice.nvim",
    event = "VeryLazy",
    enabled = false,
    opts = {
      cmdline = {
        format = {
          cmdline     = { icon = " ", lang = "vim" },
          search_down = { kind = "search", icon = "    ", lang = "regex" },
          search_up   = { kind = "search", icon = "    ", lang = "regex" },
          lua         = { icon = " ", lang = "lua" },
          help        = { icon = "" },
          input       = { view = "cmdline_input", icon = " 󰥻  " },
        },
      },
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"]                = true,
        },
      },
      presets = {
        bottom_search         = false,
        command_palette       = true,
        long_message_to_split = true,
      },
    },
    dependencies = { "MunifTanjim/nui.nvim" },
  },

  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      {
        "<m-g>",
        function()
          require("grug-far").open({
            windowCreationCommand = 'tabnew',
            prefills = { flags = vim.fn.expand("%") },
          })
        end,
        mode = "n",
        desc = "Grug finder",
      },
    },
    config = function()
      -- there is also ~/code/dotfiles/home/vim/ftplugin/grug-far.lua
    end,
  },

  {
    "rachartier/tiny-cmdline.nvim",
    init = function()
      vim.o.cmdheight = 0
    end,
  },

  {
    "gbprod/yanky.nvim",
    -- keys cover yanks/puts made before VeryLazy, so they still reach the ring
    event = "VeryLazy",
    cmd = { "YankyRingHistory", "YankyClearHistory" },
    keys = {
      { "y",  "<Plug>(YankyYank)",            mode = { "n", "x" }, desc = "Yank" },
      { "p",  "<Plug>(YankyPutAfter)",        desc = "Put after" },
      { "P",  "<Plug>(YankyPutBefore)",       desc = "Put before" },
      { "]y", "<Plug>(YankyCycleForward)",    desc = "Next paste" },
      { "[y", "<Plug>(YankyCycleBackward)",   desc = "Last paste" },
      { "=p", "<Plug>(YankyPutAfterFilter)",  desc = "paste with autoindent below" },
      { "=P", "<Plug>(YankyPutBeforeFilter)", desc = "paste with autoindent above" },
      { "P",  function() require("yanky.textobj").last_put() end, mode = "o", desc = "last put" },
    },
    dependencies = { "kkharji/sqlite.lua" },
    config = function()
      require("yanky").setup({
        preserve_cursor_position = {
          enabled = true,
        },
        textobj = {
          enabled = true,
        },
        ring = {
          storage = "sqlite",
        },
        highlight = {
          on_put  = true,
          on_yank = true,
          timer   = HighlightDuration,
        },
      })
      -- { "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank Text" },
      -- { "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Put Text After Cursor" },
      -- { "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Put Text Before Cursor" },
      -- { "gp", "<Plug>(YankyGPutAfter)", mode = { "n", "x" }, desc = "Put Text After Selection" },
      -- { "gP", "<Plug>(YankyGPutBefore)", mode = { "n", "x" }, desc = "Put Text Before Selection" },
      -- { "[y", "<Plug>(YankyCycleForward)", desc = "Cycle Forward Through Yank History" },
      -- { "]y", "<Plug>(YankyCycleBackward)", desc = "Cycle Backward Through Yank History" },
      -- { "]p", "<Plug>(YankyPutIndentAfterLinewise)", desc = "Put Indented After Cursor (Linewise)" },
      -- { "[p", "<Plug>(YankyPutIndentBeforeLinewise)", desc = "Put Indented Before Cursor (Linewise)" },
      -- { "]P", "<Plug>(YankyPutIndentAfterLinewise)", desc = "Put Indented After Cursor (Linewise)" },
      -- { "[P", "<Plug>(YankyPutIndentBeforeLinewise)", desc = "Put Indented Before Cursor (Linewise)" },
      -- { ">p", "<Plug>(YankyPutIndentAfterShiftRight)", desc = "Put and Indent Right" },
      -- { "<p", "<Plug>(YankyPutIndentAfterShiftLeft)", desc = "Put and Indent Left" },
      -- { ">P", "<Plug>(YankyPutIndentBeforeShiftRight)", desc = "Put Before and Indent Right" },
      -- { "<P", "<Plug>(YankyPutIndentBeforeShiftLeft)", desc = "Put Before and Indent Left" },
      -- { "=p", "<Plug>(YankyPutAfterFilter)", desc = "Put After Applying a Filter" },
      -- { "=P", "<Plug>(YankyPutBeforeFilter)", desc = "Put Before Applying a Filter" },
    end,
  },

  {
    "epwalsh/obsidian.nvim",
    version = "*",
    lazy = true,
    event = {
      "BufReadPre " .. Home .. "/Vaults/**.md",
      "BufNewFile " .. Home .. "/Vaults/**.md",
    },
    opts = {
      workspaces = {
        {
          name = "personal",
          path = Home .. "/Vaults/Personal",
        },
        {
          name = "work",
          path = Home .. "/Vaults/Work",
        },
      },
    },
  },

  {
    "chrisgrieser/nvim-scissors",
    cmd = { "Esnippets", "Asnippet" },
    config = function()
      local scissors = require("scissors")

      scissors.setup({
        snippetDir = vim.fn.stdpath("config") .. "/snippets",
        editSnippetPopup = {
          height  = 0.95,
          width   = 0.95,
          keymaps = {
            saveChanges = "<leader>w",
          },
        },
        jsonFormatter = "jq",
      })

      User("Esnippets", function() scissors.editSnippet() end, {})
      User("Asnippet", function() scissors.addNewSnippet() end, {})

      s_vmap("<leader>n", function() scissors.addNewSnippet() end, {}, "Add Snippet")
    end,
  },

  {
    "kevinhwang91/nvim-bqf",
    ft = "qf",
    -- config = function()
    --   s_nmap("<space>q", vim.cmd.cclose, "close quickfix")
    --   require("bqf").setup({
    --     func_map = {
    --       stoggleup = "",
    --       -- stoggledown = "",
    --     },
    --   })
    -- end,
  },

  {
    "mrshmllow/open-handlers.nvim",
    event  = "VeryLazy",
    cond   = vim.ui.open ~= nil,
    config = function()
      local oh = require("open-handlers")

      local function git_url(path)
        local match = string.match(path, "^([^/][A-Z,a-z,0-9,_.-]+/+[A-Z,a-z,0-9,_.-]+)")
        if match then
          return oh.native("https://github.com/" .. match)
        end

        return nil, nil
      end

      local function github_url(path)
        local match = string.match(path, "^github.com/([^/][A-Z,a-z,0-9,_.-]+/+[A-Z,a-z,0-9,_.-]+)")
        if match then
          return oh.native("https://github.com/" .. match)
        end

        return nil, nil
      end

      -- `brew "x"` / `cask "x"` lines in Brewfile*: open the homepage via `brew home`
      local function brewfile(path)
        if not vim.fn.expand("%:t"):match("^%.?Brewfile") or path:find("://") then
          return nil, nil
        end
        local kind, name = vim.api.nvim_get_current_line():match([=[^%s*(%a+)%s+["']([^"']+)["']]=])
        if kind ~= "brew" and kind ~= "cask" then
          return nil, nil
        end
        return vim.system({ "brew", "home", kind == "cask" and "--cask" or "--formula", name }, { text = true }, function(res)
          if res.code ~= 0 then
            vim.schedule(function() vim.notify(res.stderr, vim.log.levels.ERROR, { title = "brew home" }) end)
          end
        end)
      end

      oh.setup({
        handlers = { brewfile, github_url, git_url, oh.issue, oh.commit, oh.native },
      })
    end,
  },

  { "tpope/vim-abolish",   keys = { { "cr", mode = { "n", "x" } } } },
  {
    "tpope/vim-eunuch",
    cmd = {
      "Unlink",
      "Remove",
      "Delete",
      "Copy",
      "Move",
      "Duplicate",
      "Rename",
      "Chmod",
      "Mkdir",
      "Cfind",
      "Clocate",
      "Lfind",
      "Llocate",
      "SudoEdit",
      "SudoWrite",
      "Wall",
      "W",
    },
  },
  { "tpope/vim-repeat" },
  { "tpope/vim-rsi" },

  {
    "serhez/bento.nvim",
    config = function()
      require("bento").setup({
        -- your config options here
      })

      local api = require("bento.api")

      -- Register menu keymaps
      api.register_expand_key(";")       -- Open/expand menu
      api.register_last_buffer_key(";")  -- Label for last-accessed buffer
      api.register_collapse_key("<Esc>") -- Collapse/close menu
      api.register_prev_page_key("[")    -- Previous page (pagination)
      api.register_next_page_key("]")    -- Next page (pagination)

      -- Register built-in actions (using built-in action functions)
      -- with example keymaps and highlights
      api.register_action("open", {
        key = "<CR>",
        action = api.actions.open,
        hl = "DiagnosticVirtualTextHint",
      })
      api.register_action("delete", {
        key = "<BS>",
        action = api.actions.delete,
        hl = "DiagnosticVirtualTextError",
      })
      api.register_action("vsplit", {
        key = "|",
        action = api.actions.vsplit,
        hl = "DiagnosticVirtualTextInfo",
      })
      api.register_action("split", {
        key = "_",
        action = api.actions.split,
        hl = "DiagnosticVirtualTextInfo",
      })
      api.register_action("lock", {
        key = "*",
        action = api.actions.lock,
        hl = "DiagnosticVirtualTextWarn",
      })

      -- Set default action
      api.set_default_action("open")
    end,
  }

  -- {
  --   "serhez/bento.nvim",
  --   cmd  = { "BentoToggle", "BentoCycleMinimalMenu" },
  --   opts = { ui = {} },
  -- }, -- buffer management
  -- ALT: "aidancz/buvvers.nvim",
  -- come back when https://github.com/neovim/neovim/issues/29365 is fixed
  -- ALT: https://github.com/otavioschwanck/arrow.nvim
  -- ALT: https://github.com/j-morano/buffer_manager.nvim
  -- ALT: https://github.com/cbochs/grapple.nvim
  -- ALT: https://github.com/neovim-idea/switcher-nvim
  -- ALT: https://github.com/voxelprismatic/rabbit.nvim

  -- https://github.com/emrearmagan/atlas.nvim
  -- https://github.com/m4xshen/hardtime.nvim
  -- https://github.com/tpope/vim-apathy
  -- https://github.com/kana/vim-niceblock
  -- https://github.com/rbong/vim-buffest
  -- https://github.com/EggbertFluffle/beepboop.nvim
  -- https://github.com/esmuellert/codediff.nvim
  -- https://github.com/KabbAmine/lazyList.vim
  -- https://github.com/Makaze/watch.nvim
  -- https://github.com/TheNoeTrevino/haunt.nvim
  -- https://github.com/folke/trouble.nvim
  -- https://github.com/jokajak/keyseer.nvim
  -- https://github.com/yujinyuz/gitpad.nvim
  -- https://github.com/jay-babu/mason-nvim-dap.nvim
  -- https://github.com/igorlfs/nvim-dap-view
}
