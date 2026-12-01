-- lua/core/treesitter.lua
--
-- On nvim-treesitter `main`, highlighting is a core Neovim feature enabled with
-- vim.treesitter.start(), and indentation is provided by the plugin via
-- indentexpr. Both must be attached per-buffer via FileType autocmd.

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
  callback = function(ev)
    -- Syntax highlighting
    pcall(vim.treesitter.start, ev.buf)

    -- Indentation (experimental, provided by nvim-treesitter main)
    -- Note the single quotes around the module name; double quotes will fail.
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})