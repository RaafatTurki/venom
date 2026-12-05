local keys = require "helpers.keys"

local packui = require "pack_ui"

packui.setup {
  border = "single",
  title = " vim.pack ",
  max_width = 100,
  width_ratio = 0.9,
  height_ratio = 0.9,
  auto_check = true,   -- on setup, check remotes and notify if updates exist
  auto_update = false,  -- on setup, apply every available update automatically
  keymaps = false,
  window_keymaps = {
    close = { "q", "<Esc>" },
    toggle_mark = { "<Space>", "<Tab>" },
    mark_all = { "a" },
    update_marked = { "u" },
    update_all = { "U" },
    refresh = { "r", "R" },
    changelog = { "<CR>", "K" },
  },
}

keys.map('n','<leader>p', function() packui.open() end)
