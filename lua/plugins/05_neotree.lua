local keys = require "helpers.keys"
local icons = require "helpers.icons".icons
local events = require "neo-tree.events"

-- TODO: maybe put this somewhere globally reachable
local function lsp_rename_handler(data)
  Snacks.rename.on_rename_file(data.source, data.destination)
end

require "neo-tree".setup {
  popup_border_style = 'single',
  use_libuv_file_watcher = true,
  enable_cursor_hijack = true,
  use_popups_for_input = false,

  filesystem = {
    window = {
      mappings = {
        ["o"] = "system_open",
      },
    },

    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = false,
      hide_hidden = false,

      hide_by_name = {
        "node_modules",
        ".venom.json",
        -- "thumbs.db",
        -- ".git",
        -- ".DS_Store",
      },
    },
  },

  commands = {
    system_open = function(state)
      local _, err = vim.ui.open(state.tree:get_node():get_id())
      if err then vim.notify(err, vim.log.levels.ERROR) end
    end,
  },

  event_handlers = {
    { event = events.FILE_MOVED, handler = lsp_rename_handler },
    { event = events.FILE_RENAMED, handler = lsp_rename_handler },
  },

  window = {
    auto_expand_width = false,
    width = 30,
  },

  -- NOTE: some special files have no dedicated renderer by default,
  --       which makes neo-tree fall back to showing "<type>: <name>"
  renderers = {
    socket = {
      { "indent" },
      { "icon" },
      { "name" },
    },
    fifo = {
      { "indent" },
      { "icon" },
      { "name" },
    },
    char = {
      { "indent" },
      { "icon" },
      { "name" },
    },
    block = {
      { "indent" },
      { "icon" },
      { "name" },
    },
  },

  default_component_configs = {
    file_size = {
      enabled = false,
    },
    type = {
      enabled = false,
    },
    last_modified = {
      enabled = false,
    },
    git_status = {
      symbols = {
        added     = icons.vcs.staged,
        deleted   = icons.vcs.deleted,
        modified  = icons.vcs.modified,
        renamed   = icons.vcs.renamed,
        untracked = icons.vcs.untracked,
        ignored   = icons.vcs.ignored,
        staged    = icons.vcs.staged,
        conflict  = icons.vcs.conflicted,
        unstaged  = '',
      }
    },
    diagnostics = {
      symbols = {
        hint = icons.diag.Hint,
        info = icons.diag.Info,
        warn = icons.diag.Warn,
        error = icons.diag.Error,
      },
      highlights = {
        hint = "DiagnosticSignHint",
        info = "DiagnosticSignInfo",
        warn = "DiagnosticSignWarn",
        error = "DiagnosticSignError",
      },
    },
    symlink_target = {
      enabled = true,
    },
    icon = {
      provider = function(icon, node)
        local text, hl
        if node.type == "socket" then
          text, hl = icons.fs.socket, "SpecialKey"
        elseif node.type == "fifo" then
          text, hl = icons.fs.fifo, "SpecialKey"
        elseif node.type == "file" or node.type == "char" or node.type == "block" then
          text, hl = MiniIcons.get("file", node.name)
        elseif node.type == "directory" then
          text, hl = MiniIcons.get("directory", node.name)
          -- only set the icon text if it is not expanded
          if node:is_expanded() then text = nil end
        end

        -- set the icon text/highlight only if it exists
        if text then icon.text = text end
        if hl then icon.highlight = hl end
      end,
    },
  },
}

keys.map("n", "<C-e>", ":Neotree toggle reveal_force_cwd<CR>", "Neotree Toggle")
