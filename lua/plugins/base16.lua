-- lua/plugins/base16.lua
--
-- Changes:
--   • Falls back to a built-in colorscheme when matugen can't load
--     (first run before colors are generated, missing palette file, etc.).

return {
  'RRethy/base16-nvim',
  config = function()
    local ok, matugen = pcall(require, 'matugen')
    if ok then
      local setup_ok = pcall(matugen.setup)
      if setup_ok then
        return
      end
    end
    -- Fallback: matugen hasn't generated colors yet, or loading failed.
    pcall(vim.cmd.colorscheme, 'habamax')
  end,
}