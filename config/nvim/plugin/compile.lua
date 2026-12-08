if vim.g.loaded_compile_plugin ~= nil then return end
vim.g.loaded_compile_plugin = true
vim.g.compile_timeout = 180

local compile_buf, compile_chan, running_job, last_cmd
local run_id, raw_output = 0, {}

local function notify(msg, level) vim.notify('[compile] ' .. msg, level or vim.log.levels.WARN) end
local function send(chan, data)
  if not chan or not data or data == '' then return end
  pcall(vim.api.nvim_chan_send, chan, data)
end

local function ensure_window(buf)
  local win = vim.fn.bufwinid(buf)
  if win ~= -1 then return win end
  return vim.api.nvim_open_win(buf, false, {
    split = vim.o.splitright and 'right' or 'left',
    win = -1,
  })
end

local function populate_quickfix()
  if not (compile_buf and vim.api.nvim_buf_is_valid(compile_buf)) then
    notify('no compile buffer')
    return
  end

  local text = table.concat(raw_output)
  text = text:gsub('\27%[[%d;:?]*[ -/]*[@-~]', '') -- strip ANSI CSI for quickfix parsing
  text = text:gsub('\r', '')
  vim.fn.setqflist({}, ' ', {
    title = last_cmd and ('Compile: ' .. last_cmd) or 'Compile',
    lines = vim.split(text, '\n', { plain = true }),
  })
end

local function reset_term(buf)
  if compile_chan then
    pcall(vim.fn.chanclose, compile_chan)
    compile_chan = nil
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {})

  local chan = vim.api.nvim_open_term(buf, { force_crlf = true })
  if chan == 0 then
    compile_chan = nil
    vim.bo[buf].modifiable = false
    return nil
  end

  compile_chan = chan
  return chan
end

local function footer(label, code, started)
  local elapsed = (vim.uv.hrtime() - started) / 1e9
  local ts = os.date('%H:%M:%S')
  local took = string.format('%.2fs', elapsed)
  if code == 0 then
    return string.format('\27[32m%s\27[0m at \27[1m%s\27[0m, took \27[1m%s\27[0m, exit %d', label, ts, took, code)
  end
  return string.format('\27[31m%s (exit %d) at \27[1m%s\27[22m, took \27[1m%s\27[22m\27[0m', label, code, ts, took)
end

local function get_or_create_buf()
  if compile_buf and vim.api.nvim_buf_is_valid(compile_buf) then
    vim.bo[compile_buf].buflisted = true
    return compile_buf
  end
  compile_buf = vim.api.nvim_create_buf(true, true)
  pcall(vim.api.nvim_buf_set_name, compile_buf, '[compile]')

  vim.keymap.set('n', 'r', '<Cmd>Compile<CR>', {
    desc = 'Rerun last compile command',
    buffer = compile_buf,
    silent = true,
    nowait = true,
  })
  vim.keymap.set('n', 'q', populate_quickfix, {
    desc = 'Send compile output to quickfix',
    buffer = compile_buf,
    silent = true,
    nowait = true,
  })

  return compile_buf
end

local function run(cmd)
  run_id = run_id + 1
  local this_run = run_id
  if running_job then
    pcall(vim.fn.jobstop, running_job)
    running_job = nil
  end

  last_cmd = cmd
  local buf = get_or_create_buf()
  local win = ensure_window(buf)
  local chan = reset_term(buf)
  if not chan then
    notify('failed to open terminal')
    return
  end

  raw_output = {}
  local started = vim.uv.hrtime()
  local timed_out = false
  send(chan, '\27[1m$\27[0m ' .. cmd .. '\n')

  local width = vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_width(win) or 80
  local height = vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_height(win) or 24

  local env = vim.fn.environ()
  env.PAGER = "cat"

  -- redirect stdin to /dev/null so soammnds that read input get EOF instead of hanging
  local job = vim.fn.jobstart({ 'sh', '-c', 'exec </dev/null; exec "$@"', '--', vim.o.shell, '-c', cmd }, {
    cwd = vim.fn.getcwd(),
    env = env,
    width = width,
    height = height,
    pty = true,
    on_stdout = function(_, data, _)
      if this_run ~= run_id then return end
      local chunk = table.concat(data, '\n')
      if chunk == '' then return end
      vim.schedule(function()
        if this_run ~= run_id then return end
        raw_output[#raw_output + 1] = chunk
        send(chan, chunk)
      end)
    end,
    on_exit = function(_, code, _)
      vim.schedule(function()
        if this_run ~= run_id then return end
        running_job = nil
        if not (compile_buf and vim.api.nvim_buf_is_valid(compile_buf) and chan) then return end

        local label = 'Compilation failed'
        if timed_out then
          label = string.format('Compilation timed out after %ss', vim.g.compile_timeout)
        elseif code == 0 then
          label = 'Compilation finished'
        end
        send(chan, '\n' .. footer(label, code, started) .. '\n')

        if code ~= 0 or timed_out then populate_quickfix() end
      end)
    end,
  })

  if job <= 0 then
    running_job = nil
    send(chan, '\n' .. footer('Compilation failed to start', job, started) .. '\n')
    notify('failed to start command')
    return
  end

  running_job = job
  if vim.g.compile_timeout > 0 then
    vim.defer_fn(function()
      if this_run ~= run_id then return end
      if running_job ~= job then return end
      timed_out = true
      pcall(vim.fn.jobstop, job)
    end, vim.g.compile_timeout * 1000)
  end
end

vim.api.nvim_create_autocmd('WinResized', { callback = function()
  if not running_job or not (compile_buf and vim.api.nvim_buf_is_valid(compile_buf)) then return end
  for _, win in ipairs(vim.v.event.windows or {}) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == compile_buf then
      local width = vim.api.nvim_win_get_width(win)
      local height = vim.api.nvim_win_get_height(win)
      pcall(vim.fn.jobresize, running_job, width, height)
      return
    end
  end
end })

vim.api.nvim_create_user_command('Compile', function(opts)
  local cmd = vim.trim(opts.args)
  if cmd == '' then cmd = last_cmd end
  if not cmd then
    notify('no previous command')
    return
  end
  run(cmd)
end, { nargs = '*', complete = 'shellcmd' })
