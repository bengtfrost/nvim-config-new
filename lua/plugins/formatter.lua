-- lua/plugins/formatter.lua
--
-- Changes:
--   • JS/TS/JSX/TSX/HTML/CSS/SCSS now use `prettierd` (with `prettier` as
--     fallback) — the standard Node/npm formatter stack.
--   • `dprint` retained for json/yaml (already working, no need to churn).
--   • Markdown left disabled as before; enable `prettierd` there if desired.

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo", "Format" },
    keys = {
      {
        "<leader>fd",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format Document/Selection",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format" },
        toml = { "taplo" },
        bash = { "shfmt" },
        sh = { "shfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        -- JSON / YAML: keep dprint (already configured and working)
        json = { "dprint" },
        yaml = { "dprint" },
        -- JS / TS / HTML / CSS: Node/npm standard (prettierd is fast, prettier
        -- is the fallback if prettierd isn't installed).
        javascript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        scss = { "prettierd", "prettier", stop_after_first = true },
        -- markdown = { "prettierd", "prettier", stop_after_first = true }, -- enable if wanted
      },
      format_on_save = {
        -- 5s: dprint can exceed 2s on a cold cache while compiling WASM plugins
        timeout_ms = 5000,
        lsp_format = "fallback",
      },
      formatters = {
        shfmt = { args = { "-i", "2" } },
        ["clang-format"] = {
          args = { "--style=llvm", "-assume-filename", "$FILENAME" },
        },
      },
    },
  },
}