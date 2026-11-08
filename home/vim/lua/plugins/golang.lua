return {
  {
    "ray-x/go.nvim",
    dependencies = { "ray-x/guihua.lua" },
    ft = "go",
    config = function()
      require("go").setup({
        lsp_gofumpt = false,
        gofmt = "golines",

        usePlaceholders = true,
        -- gofumpt = true,
        -- staticcheck = true,
        -- analyses = {
        --   unusedparams = true,
        -- },
        hints = {
          assignVariableTypes = true,
          compositeLiteralFields = true,
          compositeLiteralTypes = true,
          constantValues = true,
          functionTypeParameters = true,
          parameterNames = true,
          rangeVariableTypes = true,
        },

        max_line_len = 120,
        lsp_cfg = {
          settings = {
            gopls = {
              completeUnimported = true,
              analyses = {
                appends = true,
                asmdecl = true,
                assign = true,
                atomic = true,
                bools = true,
                buildtag = true,
                cgocall = true,
                composite = true,
                copylock = true,
                defers = true,
                directive = true,
                errorsas = true,
                framepointer = true,
                httpresponse = true,
                ifaceassert = true,
                loopclosure = true,
                lostcancel = true,
                modernize = true,
                nilfunc = true,
                printf = true,
                shift = true,
                sigchanyzer = true,
                slog = true,
                stdmethods = true,
                stdversion = true,
                stringintconv = true,
                structtag = true,
                testinggoroutine = true,
                tests = true,
                timeformat = true,
                ST1005 = false,
                unmarshal = true,
                unreachable = true,
                unsafeptr = true,
                unusedparams = true,
                unusedresult = true,
                unusedvariable = true,
              },
              staticcheck = true,
            },
            handlers = {},
          },
        },
        lsp_keymaps = false,
        lsp_codelens = true,
        lsp_document_formatting = false,
        lsp_inlay_hints = {
          enable = false,
        },
        -- a table here is passed to the global vim.diagnostic.config() and
        -- overrides mason_lsp.lua's settings for every buffer
        diagnostic = false,
      })
    end,
  },
}

-- vim.cmd("autocmd FileType go nmap <Leader>gc :lua require('go.comment').gen()")
