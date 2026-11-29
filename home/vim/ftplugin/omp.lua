-- omp is a subset of markdown: inherit every markdown ftplugin (runtime, plugins, ftplugin/markdown.lua)
vim.cmd("runtime! ftplugin/markdown.{vim,lua} ftplugin/markdown_*.{vim,lua} ftplugin/markdown/*.{vim,lua}")
