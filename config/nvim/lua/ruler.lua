---@param itms table<string>
local function join(itms)
  return vim.iter(itms)
    :filter(function(e) return e ~= "" end)
    :join " "
end

local function diagnostics()
  local counts = vim.diagnostic.count(vim.api.nvim_get_current_buf())
  local errors = counts[vim.diagnostic.severity.ERROR] or 0
  local warns = counts[vim.diagnostic.severity.WARN] or 0
  local infos = counts[vim.diagnostic.severity.INFO] or 0
  local hints = counts[vim.diagnostic.severity.HINT] or 0
  return join {
    errors > 0 and ("%#DiagnosticError#󰅚 " .. errors .. "%*") or "",
    warns > 0 and ("%#DiagnosticWarn#󰀪 " .. warns .. "%*") or "",
    infos > 0 and ("%#DiagnosticInfo#󰋽 " .. infos .. "%*") or "",
    hints > 0 and ("%#DiagnosticHint#󰌶 " .. hints .. "%*") or "",
  }
end

local function git_diff()
  local diff = vim.b.minidiff_summary
  if diff == nil then return "" end
  return join {
    (diff.add ~= nil and diff.add > 0) and ("%#MiniDiffSignAdd#+" .. diff.add.. "%*") or "",
    (diff.change ~= nil and diff.change > 0) and ("%#MiniDiffSignChange#~" .. diff.change.. "%*") or "",
    (diff.delete ~= nil and diff.delete > 0) and ("%#MiniDiffSignDelete#-" .. diff.delete .. "%*") or "",
  }
end

return function()
  return join { "%#Delimiter#%t%*", git_diff(), diagnostics(), "%m", "%#TabLineSel# %l:%c %*" }
end
