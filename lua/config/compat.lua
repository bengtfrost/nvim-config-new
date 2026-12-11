-- Compatibility shims for Neovim 0.13+ deprecations.
-- Must be required very early, before any plugin touches these APIs.

-- vim.F.if_nil was renamed to vim.nonnil in 0.13.
-- Plenary is archived and will never receive a fix; LuaSnip and telescope
-- have partial or self-contained shims. This alias silences the warning
-- for every plugin in one place.
if vim.F and vim.F.if_nil and vim.nonnil then
  vim.F.if_nil = vim.nonnil
end

-- vim.hl.on_yank is deprecated in favour of vim.hl.hl_op.
-- This config calls vim.hl.hl_op() directly in its TextYankPost autocmd
-- (see init.lua), so no shim is needed here. Plugins that still call
-- on_yank will emit their own warnings until upstream updates them.
