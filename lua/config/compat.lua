-- Compatibility shims for Neovim 0.13+ deprecations.
-- Must be required very early, before any plugin touches these APIs.

-- vim.F.if_nil was renamed to vim.nonnil in 0.13.
-- Plenary is archived and will never receive a fix; LuaSnip and telescope
-- have partial or self-contained shims. This alias silences the warning
-- for every plugin in one place.
if vim.F and vim.F.if_nil and vim.nonnil then
  vim.F.if_nil = vim.nonnil
end

-- vim.hl.on_yank was replaced by the more general vim.hl.hl_op in 0.13.
-- We keep on_yank as an alias so older snippets or plugins still work.
if vim.hl and vim.hl.on_yank and vim.hl.hl_op then
  vim.hl.on_yank = function(opts)
    opts = opts or {}
    opts.higroup = opts.higroup or "Visual"
    return vim.hl.hl_op(opts)
  end
end
