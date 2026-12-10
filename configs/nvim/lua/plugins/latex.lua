-- =========================================================
-- LaTeX: VimTeX (compile, view, SyncTeX) + texlab (LSP, see languages/)
-- Overleaf-like workflow: open a .tex file -> continuous compile starts,
-- save -> PDF in Zathura refreshes, errors land in quickfix without
-- stealing focus.
--
-- Keys (localleader = ","):
--   ,ll  toggle continuous compile     ,lv  jump to cursor position in PDF
--   ,le  show errors (quickfix)        ,lt  table of contents
--   ,lk  stop compiler                 ,lc  clean aux files
--   Ctrl+click in Zathura              jump back to the source line
-- =========================================================

return {
  {
    "lervag/vimtex",
    lazy = false, -- VimTeX must not be lazy-loaded (breaks inverse search)
    init = function()
      -- Wayland: plain zathura mode needs xdotool for window tracking,
      -- zathura_simple skips that but keeps SyncTeX both ways.
      vim.g.vimtex_view_method = "zathura_simple"

      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk = {
        continuous = 1,
        options = {
          "-pdf",
          "-synctex=1",
          "-interaction=nonstopmode",
          "-file-line-error",
          "-verbose",
        },
      }

      -- Open quickfix on errors only, don't move the cursor into it.
      vim.g.vimtex_quickfix_mode = 2
      vim.g.vimtex_quickfix_open_on_warning = 0
      vim.g.vimtex_quickfix_ignore_filters = {
        "Underfull",
        "Overfull",
        "Font shape",
        "Package hyperref Warning",
      }

      -- Completion/diagnostics come from texlab; avoid duplicate popups.
      vim.g.vimtex_complete_enabled = 0
    end,
    config = function()
      local group = vim.api.nvim_create_augroup("VimtexOverleaf", { clear = true })

      -- Start continuous compilation when a project is opened (once per project).
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VimtexEventInitPost",
        callback = function()
          vim.cmd([[if !b:vimtex.compiler.is_running() | call vimtex#compiler#start() | endif]])
        end,
      })

      -- Prose-friendly editing in .tex buffers.
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "tex", "bib" },
        callback = function()
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.spell = true
          vim.opt_local.spelllang = { "cs", "en" }
          -- move by visual lines when wrapped
          vim.keymap.set({ "n", "x" }, "j", "gj", { buffer = true })
          vim.keymap.set({ "n", "x" }, "k", "gk", { buffer = true })
        end,
      })
    end,
  },
}
