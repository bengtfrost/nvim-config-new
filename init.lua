-- ~/.config/nvim/init.lua
--
-- Design notes:
--   • vim.loop → vim.uv, vim.highlight.on_yank → vim.hl.on_yank (0.11+/0.12)
--   • Treesitter highlighting/indent is wired via core.treesitter (main-branch API)
--   • Colorscheme is handled exclusively by plugins/base16.lua (not here)

-- Set leader key BEFORE loading plugins/keymaps
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Load core options FIRST
require("core.options")

-- Configure diagnostics BEFORE keymaps
-- (Neovim 0.11+ installs default diagnostic keymaps like <leader>e when this runs;
--  we must set our own keymaps AFTER this so they override the defaults)
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    source = true,
    border = "rounded",
  },
})

-- Load core keymaps AFTER diagnostic config so our maps take precedence
require("core.keymaps")

-- Treesitter highlighting/indent autocmd (main-branch API)
require("core.treesitter")

-- [[ Install lazy.nvim package manager ]]
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local parent_dir = vim.fn.fnamemodify(lazypath, ":h")
  if vim.fn.isdirectory(parent_dir) == 0 then
    vim.fn.mkdir(parent_dir, "p")
  end
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and load plugins via lazy.nvim ]]
require("lazy").setup({
  { import = "plugins" },
}, {
  checker = { enabled = true, notify = false },
  change_detection = { enabled = true, notify = false },
  rocks = {
    hererocks = false,
  },
})

-- [[ Disable Unused Default Providers ]]
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- Ensure sign column is always present to prevent text jitter
vim.opt.signcolumn = "yes:1"

-- [[ Reduce LSP logging verbosity (show only warnings and errors) ]]
vim.lsp.log.set_level("warn")

-- [[ Auto Commands ]]

-- Highlight yanked text briefly
local highlight_group = vim.api.nvim_create_augroup("YankHighlight", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = highlight_group,
  pattern = "*",
  callback = function()
    vim.hl.on_yank({ timeout = 300 })
  end,
})

-- Auto-close NvimTree when it's the last window remaining.
-- If `:quit` is blocked by an unsaved buffer (E37) we notify instead of
-- silently swallowing the error; the tree stays visible and the user can
-- save or `:q!` manually.
local nvimtree_group = vim.api.nvim_create_augroup("NvimTreeClose", { clear = true })
vim.api.nvim_create_autocmd("BufEnter", {
  group = nvimtree_group,
  pattern = "*",
  callback = function()
    local wins = vim.api.nvim_list_wins()
    if #wins == 1 then
      local win = wins[1]
      if vim.api.nvim_win_is_valid(win) then
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "NvimTree" then
          vim.defer_fn(function()
            local current_wins = vim.api.nvim_list_wins()
            if #current_wins == 1 and vim.api.nvim_win_is_valid(current_wins[1]) then
              local current_buf = vim.api.nvim_win_get_buf(current_wins[1])
              if vim.bo[current_buf].filetype == "NvimTree" then
                local ok = pcall(vim.cmd.quit)
                if not ok then
                  vim.notify(
                    "NvimTree not auto-closed: unsaved buffers. Save or use :q! to exit.",
                    vim.log.levels.INFO
                  )
                end
              end
            end
          end, 50)
        end
      end
    end
  end,
})
