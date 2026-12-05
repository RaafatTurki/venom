local keys = require "helpers.keys"

local M = {}

local ns = vim.api.nvim_create_namespace("better_qflist_code")
local MAX_ITEMS, MAX_LEN = 1000, 500
local FNAME_WIDTH = 31


local function lang_of(bufnr)
  local ft = vim.bo[bufnr].filetype
  if ft == "" then ft = vim.filetype.match({ filename = vim.api.nvim_buf_get_name(bufnr) }) or "" end
  local lang = vim.treesitter.language.get_lang(ft)
  return lang and vim.treesitter.language.add(lang) and lang or nil
end

local function hl_code(qfbuf, row, col, text, lang)
  local ok, parser = pcall(vim.treesitter.get_string_parser, text, lang)
  if not ok then return end
  parser:parse(true)
  parser:for_each_tree(function(tree, ltree)
    local query = vim.treesitter.query.get(ltree:lang(), "highlights")
    if not query then return end
    for id, node, meta in query:iter_captures(tree:root(), text) do
      local name = query.captures[id]
      if name:sub(1, 1) ~= "_" then
        local _, sc, _, ec = node:range()
        pcall(vim.api.nvim_buf_set_extmark, qfbuf, ns, row, col + sc, {
          end_col = col + ec,
          hl_group = "@" .. name .. "." .. ltree:lang(),
          priority = tonumber(meta.priority) or vim.hl.priorities.treesitter,
        })
      end
    end
  end)
end

local function highlight_code(qfbuf, code, first_row, last_row)
  if not vim.api.nvim_buf_is_valid(qfbuf) then return end
  vim.api.nvim_buf_clear_namespace(qfbuf, ns, first_row, last_row)

  local langs = {}
  for i = 1, math.min(#code, MAX_ITEMS) do
    local c = code[i]
    if langs[c.bufnr] == nil then langs[c.bufnr] = lang_of(c.bufnr) or false end
    if langs[c.bufnr] then hl_code(qfbuf, c.row, c.col, c.text, langs[c.bufnr]) end
  end
end


local function fmt_fname(bufnr)
  if bufnr == 0 then return "" end
  local name = vim.fn.bufname(bufnr)
  name = name == "" and "[No Name]" or vim.fn.fnamemodify(name, ":~")
  if #name > FNAME_WIDTH then name = "…" .. name:sub(1 - FNAME_WIDTH) end
  return ("%-" .. FNAME_WIDTH .. "s"):format(name)
end

local function pos_format(items)
  local lw, cw = 1, 1
  for _, e in ipairs(items) do
    if e.valid == 1 then
      lw = math.max(lw, #tostring(e.lnum))
      cw = math.max(cw, #tostring(e.col))
    end
  end
  return "%" .. lw .. "d:%-" .. cw .. "d"
end

local function is_code(e)
  return e.type == "" and e.bufnr > 0 and e.text ~= "" and #e.text <= MAX_LEN
    and not e.text:find("\n", 1, true)
end

-- lines look like `lnum:col fname  [type letter] text`
function M.qftextfunc(info)
  local what = { id = info.id, items = 0, qfbufnr = 0 }
  local list = info.quickfix == 1 and vim.fn.getqflist(what) or vim.fn.getloclist(info.winid, what)
  local pos_fmt = pos_format(list.items)

  local lines, code = {}, {}
  for i = info.start_idx, info.end_idx do
    local e = list.items[i]
    local line = e.text

    if e.valid == 1 then
      local qtype = e.type == "" and "" or e.type:sub(1, 1):upper() .. " "
      line = ("%s %s  %s%s"):format(pos_fmt:format(e.lnum, e.col), fmt_fname(e.bufnr), qtype, e.text)
      if is_code(e) then
        table.insert(code, { row = i - 1, col = #line - #e.text, text = e.text, bufnr = e.bufnr })
      end
    end

    table.insert(lines, line)
  end

  -- nvim writes lines into the qf after we return hence why we highlight on next tick
  if #code > 0 then
    vim.schedule(function() highlight_code(list.qfbufnr, code, info.start_idx - 1, info.end_idx) end)
  end
  return lines
end

vim.o.quickfixtextfunc = '{info -> v:lua.require("helpers.better_qflist").qftextfunc(info)}'


-- NOTE: the commented out keybinds are for looping around the quickfix list
keys.map({ "x", "n" }, "<S-Up>", function()
  local ok = pcall(vim.cmd.cprev)
  -- if not ok then pcall(vim.cmd.clast) end
end, "QFList previous")
keys.map({ "x", "n" }, "<S-Down>", function()
  local ok = pcall(vim.cmd.cnext)
  -- if not ok then pcall(vim.cmd.cfirst) end
end, "QFList next")

return M
