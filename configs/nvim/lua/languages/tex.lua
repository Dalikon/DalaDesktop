-- lua/languages/tex.lua
-- texlab: completion (commands, \ref, \cite from .bib), diagnostics, outline.
-- Building/viewing is done by VimTeX (plugins/latex.lua), not texlab.

---@type vim.lsp.Config
return {
  cmd = { "texlab" },
  filetypes = { "tex", "plaintex", "bib" },
  root_markers = { ".latexmkrc", "latexmkrc", "Makefile", ".git" },
  settings = {
    texlab = {
      build = { onSave = false },
      chktex = { onOpenAndSave = false, onEdit = false },
      diagnosticsDelay = 300,
      latexFormatter = "none",
    },
  },
}
