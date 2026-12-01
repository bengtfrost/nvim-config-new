-- lua/plugins/treesitter.lua
--
-- nvim-treesitter `main` branch — required for Neovim 0.12+.
-- master branch is frozen and crashes with "attempt to call method 'range'".
--
-- main-branch API:
--   • No `ensure_installed`; use require('nvim-treesitter').install({...})
--   • No `highlight` / `indent` options; use FileType autocmd + vim.treesitter.start()
--   • Does NOT support lazy-loading — must be eager

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",

  config = function()
    local ok, ts = pcall(require, "nvim-treesitter")
    if not ok or type(ts.install) ~= "function" then
      vim.notify(
        "nvim-treesitter: `install()` not found. You are probably still on the "
          .. "master branch. Delete both the plugin directory AND the "
          .. "`nvim-treesitter` entry in lazy-lock.json, then restart.",
        vim.log.levels.ERROR
      )
      return
    end

    ts.setup({
      -- install_dir = vim.fn.stdpath("data") .. "/site", -- default, override if needed
    })

    ts.install({
      "python",
      "javascript",
      "typescript",
      "tsx",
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
    })
  end,
}