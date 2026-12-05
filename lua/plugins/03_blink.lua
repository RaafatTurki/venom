local icons = require "helpers.icons".icons
local pack_hooks = require "helpers.pack_hooks"

local cmp = require "blink-cmp"

local is_building = false

local function build()
  if is_building then return end
  is_building = true
  vim.notify("blink.cmp: building", vim.log.levels.INFO)

  vim.system({
    vim.v.progpath, "--headless", "-u", "NONE", "-i", "NONE",
    "--cmd", "packadd blink.lib",
    "--cmd", "packadd blink.cmp",
    "-c", "lua local ok, err = require('blink.cmp').build():pwait() if not ok then io.stderr:write(tostring(err)) vim.cmd.cquit() end",
    "-c", "qa!",
  }, { text = true }, function(res)
    vim.schedule(function()
      is_building = false
      if res.code == 0 then
        vim.notify("blink.cmp: fuzzy matcher built, restart nvim", vim.log.levels.INFO)
      else
        vim.notify(("blink.cmp: build failed (exit %d)\n%s"):format(res.code, vim.trim(res.stderr or "")), vim.log.levels.ERROR)
      end
    end)
  end)
end

-- NOTE: things that run build()
pack_hooks.on("blink.cmp", build)
vim.api.nvim_create_user_command("BlinkBuild", build, { desc = "Build blink.cmp's fuzzy matcher in the background" })
if not cmp.library_available() then build() end


cmp.setup {
  enabled = function()
    if vim.b.large_buf then return false end
    -- if vim.tbl_contains({ "cpp" }, vim.bo.filetype) then return false end
    if vim.bo.buftype == "prompt" then return false end
    if vim.b.completion == false then return false end

    return true
  end,

  keymap = {
    ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
    ['<C-e>'] = { 'hide', 'fallback' },
    ['<CR>'] = { 'accept', 'fallback' },

    ['<Tab>'] = { 'snippet_forward', 'fallback' },
    ['<S-Tab>'] = { 'snippet_backward', 'fallback' },

    ['<Up>'] = {},
    ['<Down>'] = {},
    ['<C-Up>'] = { 'select_prev', 'fallback' },
    ['<C-Down>'] = { 'select_next', 'fallback' },

    ['<C-k>'] = { 'scroll_documentation_up', 'fallback' },
    ['<C-j>'] = { 'scroll_documentation_down', 'fallback' },
  },

  completion = {
    trigger = {
      show_on_insert_on_trigger_character = false,
    },
    menu = {
      draw = {
        treesitter = {},
      },
      border = 'single',
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
      window = {
        border = 'single'
      },
    },
    list = {
      selection = {
        auto_insert = function(ctx)
          if ctx.mode == 'cmdline' then return true end
          return false
        end
      }
    },
    -- ghost_text = {
    --   enabled = true
    -- },
  },

  signature = {
    enabled = true,
    window = {
      border = 'single',
    }
  },

  appearance = {
    kind_icons = icons.kind,
  },

  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
    providers = {
      path = {
        name = 'path',
        module = 'blink.cmp.sources.path',
        score_offset = 3,
        opts = {
          trailing_slash = false,
          label_trailing_slash = true,
          get_cwd = function(context) return vim.fn.expand(('#%d:p:h'):format(context.bufnr)) end,
          show_hidden_files_by_default = false,
        }
      },
      snippets = {
        name = 'snippets',
        module = 'blink.cmp.sources.snippets',
        score_offset = -3,
        opts = {
          friendly_snippets = false,
          search_paths = { vim.fn.stdpath('config') .. '/snippets' },
          global_snippets = { 'all' },
          extended_filetypes = {},
          ignored_filetypes = {},
        }

        --- Example usage for disabling the snippet provider after pressing trigger characters (i.e. ".")
        -- enabled = function(ctx) return ctx ~= nil and ctx.trigger.kind == vim.lsp.protocol.CompletionTriggerKind.TriggerCharacter end,
      },
      buffer = {
        name = 'buffer',
        module = 'blink.cmp.sources.buffer',
      },
      lsp = {
        name = 'lsp',
        fallbacks = { 'buffer' },
      },
    },
  },
}
