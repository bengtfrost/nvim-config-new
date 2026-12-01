-- lua/plugins/git.lua
--
-- New: gitsigns.nvim for inline git hunks, blame, and navigation.

return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
      untracked = { text = "┆" },
    },
    signcolumn = true,
    numhl = false,
    linehl = false,
    word_diff = false,
    watch_gitdir = { follow_files = true },
    attach_to_untracked = true,
    current_line_blame = false,
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol",
      delay = 1000,
    },
    sign_priority = 6,
    update_debounce = 100,
    max_file_length = 40000,
  },
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    -- Navigation (no leader needed)
    map("n", "]h", function()
      if vim.v.count > 0 then gs.nav_hunk("count") else gs.next_hunk() end
    end, "Next Hunk")

    map("n", "[h", function()
      if vim.v.count > 0 then gs.nav_hunk("count", { backward = true }) else gs.prev_hunk() end
    end, "Prev Hunk")

    -- Actions under <leader>g (co-exists with comment maps gc/gb)
    map("n", "<leader>gs", gs.stage_hunk, "Stage Hunk")
    map("v", "<leader>gs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage Hunk")

    map("n", "<leader>gr", gs.reset_hunk, "Reset Hunk")
    map("v", "<leader>gr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset Hunk")

    map("n", "<leader>gS", gs.stage_buffer, "Stage Buffer")
    map("n", "<leader>gR", gs.reset_buffer, "Reset Buffer")
    map("n", "<leader>gp", gs.preview_hunk, "Preview Hunk")
    map("n", "<leader>gB", function() gs.blame_line({ full = true }) end, "Blame Line")
    map("n", "<leader>gD", gs.diffthis, "Diff This")
    map("n", "<leader>gt", gs.toggle_current_line_blame, "Toggle Line Blame")
  end,
}