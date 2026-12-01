-- lua/plugins/comment.lua
--
-- Changes:
--   • Lazy-loaded via `keys` using <Plug> mappings.
--   • Separate normal/visual <Plug> targets (Comment.nvim's `_current` form
--     is normal-mode; the range form is visual).

return {
  "numToStr/Comment.nvim",
  keys = {
    { "<leader>gc", "<Plug>(comment_toggle_linewise_current)",  desc = "Toggle line comment",  mode = "n" },
    { "<leader>gc", "<Plug>(comment_toggle_linewise)",          desc = "Toggle line comment",  mode = "v" },
    { "<leader>gb", "<Plug>(comment_toggle_blockwise_current)", desc = "Toggle block comment", mode = "n" },
    { "<leader>gb", "<Plug>(comment_toggle_blockwise)",         desc = "Toggle block comment", mode = "v" },
  },
  opts = {
    -- Our own maps are registered above; disable plugin defaults.
    create_default_mappings = false,
    padding = true,
    ignore = nil,
  },
}