-- lua/plugins/treesitter.lua
--
-- Changes:
--   • Pinned to the `master` branch to match the `configs.setup()` API.
--   • Uses require("nvim-treesitter.configs") — the correct entry point for
--     that branch. (The `main` branch, which lazy.nvim defaults to, removed
--     ensure_installed/highlight/indent.)

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "master",
  build = ":TSUpdate",
  event = { "BufReadPost", "BufNewFile" },
  config = function()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "python",
        "javascript",
        "typescript",
        "lua",
        "query",
        "vim",
        "vimdoc",
        "rust",
        "c",
        "cpp",
        "bash",
        "html",
        "css",
        "json",
        "yaml",
        "markdown",
        "markdown_inline",
      },
      highlight = { enable = true },
      indent = { enable = true },
    })
  end,
}