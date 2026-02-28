-- Auto commands for IME switching
local M = {}

local state = require("ime-switch.state")
local platform = require("ime-switch.platform")

-- Debug mode
M.debug = false

local function log(msg)
  if M.debug then
    vim.notify("[ime-switch] " .. msg, vim.log.levels.INFO)
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup("ImeSwitch", { clear = true })
  
  log("Setting up IME switch autocmds")
  log("Platform: " .. tostring(platform.os_name))
  
  -- 进入 Normal 模式: 保存当前输入法，切换到英文
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = group,
    pattern = "*:n",  -- 从任意模式到 Normal
    callback = function(ev)
      log("ModeChanged -> Normal: " .. tostring(ev.match))
      local current = platform.get()
      log("Current IME: " .. tostring(current))
      if current then
        state.save_insert_ime(current)
        log("Saved IME: " .. tostring(current))
      end
      local result = platform.set_to_english()
      log("set_to_english result: " .. tostring(result))
    end,
  })
  
  -- 进入 Insert 模式: 恢复上次保存的输入法
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = group,
    pattern = "*:i",  -- 从任意模式到 Insert
    callback = function(ev)
      log("ModeChanged -> Insert: " .. tostring(ev.match))
      local saved = state.get_saved_ime()
      log("Saved IME to restore: " .. tostring(saved))
      if saved then
        local result = platform.set(saved)
        log("set result: " .. tostring(result))
      end
    end,
  })
  
  -- 进入命令行: 切换到英文
  vim.api.nvim_create_autocmd("CmdlineEnter", {
    group = group,
    callback = function()
      log("CmdlineEnter")
      local current = platform.get()
      if current then
        state.save_before_cmdline(current)
        log("Saved before cmdline: " .. tostring(current))
      end
      platform.set_to_english()
    end,
  })
  
  -- 退出命令行: 恢复
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    callback = function()
      log("CmdlineLeave")
      local saved = state.get_before_cmdline()
      log("Restoring from cmdline: " .. tostring(saved))
      if saved then
        platform.set(saved)
      end
    end,
  })
  
  log("IME switch setup complete")
end

return M