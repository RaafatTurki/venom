-- a small hook mechanism on top of vim.pack's PackChanged event

local M = {}
local hooks = {}

--- @param kinds? string[]
function M.on(name, fn, kinds)
  table.insert(hooks, { name = name, fn = fn, kinds = kinds or { "install", "update" } })
end

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack_hooks", { clear = true }),
  callback = function(ev)
    for _, hook in ipairs(hooks) do
      if hook.name == ev.data.spec.name and vim.tbl_contains(hook.kinds, ev.data.kind) then
        hook.fn(ev.data)
      end
    end
  end,
})

return M
