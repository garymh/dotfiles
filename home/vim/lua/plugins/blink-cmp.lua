-- item -> { keyword, matched }; weak keys so finished completion lists can be collected
local typo_free = setmetatable({}, { __mode = "k" })

--- true when every char of `needle` appears in order in `haystack` (fuzzy match without typos)
local function is_subsequence(needle, haystack)
  local pos = 1
  for i = 1, #needle do
    pos = haystack:find(needle:sub(i, i), pos, true)
    if not pos then return false end
    pos = pos + 1
  end
  return true
end

--- A snippet that matches the typed keyword without relying on blink's typo
--- tolerance (max_typos lets "cask" match a "case" snippet).
local function is_clean_snippet(item, keyword)
  if item.kind ~= vim.lsp.protocol.CompletionItemKind.Snippet then return false end
  local cached = typo_free[item]
  if not cached or cached[1] ~= keyword then
    cached = { keyword, is_subsequence(keyword:lower(), (item.filterText or item.label):lower()) }
    typo_free[item] = cached
  end
  return cached[2]
end

--- Sort: typo-free snippets above everything except exact matches
local function snippets_first(a, b)
  local ctx = require("blink.cmp").get_context()
  local keyword = ctx and ctx.line:sub(ctx.bounds.start_col, ctx.bounds.start_col + ctx.bounds.length - 1) or ""
  local a_snip, b_snip = is_clean_snippet(a, keyword), is_clean_snippet(b, keyword)
  if a_snip ~= b_snip then return a_snip end
end

return {
  "saghen/blink.cmp",
  event = { "InsertEnter", "CmdlineEnter" },
  build = function()
    require('blink.cmp').build():pwait()
  end,

  opts = {
    keymap = { preset = "super-tab" },

    snippets = { preset = "luasnip" },

    cmdline = {
      keymap = { ['<Tab>'] = { 'show', 'accept' }, },
      completion = {
        ghost_text = {
          enabled = true,
        },
        menu = {
          auto_show = function(ctx)
            return vim.fn.getcmdtype() == ':'
          end,
        }
      },
    },

    signature = {
      enabled = true,
      window = { show_documentation = false },
    },

    fuzzy = {
      sorts = {
        'exact',
        snippets_first,
        'score',
        'sort_text',
      },
    },

    completion = {
      list = { selection = { preselect = false, auto_insert = true } },
      ghost_text = {
        enabled = true,
        show_without_selection = true,
      },

      menu = {
        draw = {
          padding = { 2, 2 },
          columns = { { "kind_icon", "label", gap = 2 }, { "source_name" } },
          treesitter = { "lsp" },
          components = {
            label = {
              text = function(ctx)
                return require("colorful-menu").blink_components_text(ctx)
              end,
              highlight = function(ctx)
                return require("colorful-menu").blink_components_highlight(ctx)
              end,
            },
          },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200,
      }
    },

    sources = {
      per_filetype = {
        lua = { inherit_defaults = true, "lazydev" },
      },
      providers = {
        -- default is fallbacks = { 'buffer' }: buffer words only when the LSP returns nothing
        lsp = { fallbacks = {} },
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
      },
    },
  },

  opts_extend = { "sources.default" },

  dependencies = {
    'saghen/blink.lib',
    {
      "rafamadriz/friendly-snippets",
      config = function()
        require("luasnip.loaders.from_vscode").lazy_load()
      end,
    },
    { "xzbdmw/colorful-menu.nvim" },
    {
      "L3MON4D3/LuaSnip",
      build = "make install_jsregexp",
    },
    {
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = {
          { path = "${3rd}/luv/library", words = { "vim%.uv" }, },
          { path = "LazyVim",            words = { "LazyVim" } },
          "lazy.nvim",
        },
      },
    },
  },
}
