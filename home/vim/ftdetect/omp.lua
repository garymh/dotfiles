-- omp's external-editor prompt files: markdown plus omp-only settings (ftplugin/omp.lua).
-- A pattern outranks the `md` extension rule, so these never pass through filetype=markdown.
vim.filetype.add({
  pattern = {
    [".*/omp%-editor%-.*%.omp%.md"] = "omp",
  },
})

vim.treesitter.language.register("markdown", "omp")
