-- lua/plugins/utils.lua
--
-- Changes:
--   • which-key: dropped the mini.icons dep (which-key has built-in icons).
--   • which-key: added group definitions for discoverability.
--   • mini.icons: now eagerly loaded at priority 1000 and mocked as
--     nvim-web-devicons so plugins get icons without the heavier dep.
--   • trouble: dropped the nvim-web-devicons dep.

return {
  -- WhichKey
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      local wk = require("which-key")

      wk.setup({
        plugins = {
          marks = true,
          registers = true,
          spelling = {
            enabled = true,
            suggestions = 20,
          },
        },
        icons = {
          breadcrumb = "»",
          separator = "➜",
          group = "+",
        },
        layout = {
          height = { min = 4, max = 25 },
          width = { min = 20, max = 50 },
          spacing = 3,
          align = "left",
        },
        win = {
          border = "rounded",
          padding = { 1, 2, 1, 2 },
        },
      })

      wk.add({
        { "<leader>b", group = "Buffers" },
        { "<leader>d", group = "Diagnostics" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git / Comments" },
        { "<leader>r", group = "Refactor" },
        { "<leader>w", group = "Workspace" },
        { "<leader>x", group = "Trouble" },
      })
    end,
  },

  -- Mini Icons — also mocks nvim-web-devicons globally so plugins that
  -- expect the legacy API (nvim-tree, lualine, trouble, …) get icons
  -- without pulling in nvim-web-devicons.
  {
    "echasnovski/mini.icons",
    lazy = false,
    priority = 1000,
    config = function()
      require("mini.icons").setup()
      require("mini.icons").mock_nvim_web_devicons()
    end,
  },

  -- Auto-pairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup()
    end,
  },

  -- Trouble (better diagnostics)
  {
    "folke/trouble.nvim",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
      { "<leader>xq", "<cmd>Trouble quickfix toggle<cr>",    desc = "Quickfix (Trouble)" },
      { "<leader>xl", "<cmd>Trouble loclist toggle<cr>",     desc = "Location List (Trouble)" },
    },
    opts = {
      use_diagnostic_signs = true,
    },
  },

  -- Mini Surround
  {
    "echasnovski/mini.surround",
    version = "*",
    config = function()
      require("mini.surround").setup()
    end,
  },
}