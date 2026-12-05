local keys = require "helpers.keys"

-- NOTE: this is a modified version of visit https://www.reddit.com/r/neovim/comments/1gbbnsq/minimal_macro_plugin_in_11_lines

vim.api.nvim_create_autocmd('RecordingLeave',{callback=function ()
  local regcontents = vim.v.event.regcontents --[[@as string]]
  if regcontents~='' then
    vim.schedule_wrap(vim.notify)('Recorded macro: '..vim.fn.keytrans(regcontents))
  else
    vim.schedule_wrap(vim.notify)('Empty macro, previous recoding is kept')
    vim.schedule_wrap(function (prev) vim.fn.setreg('q',prev) end)(vim.fn.getreg'q')
  end
end})


-- start and stop recording a macro, if the recorded macro is empty, keep previous macro
keys.map('n','q','(reg_recording()==""?"qq":"q")',{expr=true})

-- execute macro safely (e.g. it wont execute if recoding or executing macros)
keys.map('n','Q','(reg_recording()==""&&reg_executing()==""?":norm! @q\r":"")',{expr=true})

-- modify the current macro, if passed input is empty (or just space) don't do anything
keys.map('n','cq',':let b:_t=input(">",keytrans(@q))|let @q=(trim(b:_t)!=""?nvim_replace_termcodes(b:_t,1,1,1):@q)\r')
