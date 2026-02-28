local M = {}

-- Debug mode
M.debug = false

function M.setup(opts)
  opts = opts or {}
  
  -- Enable debug mode if requested
  if opts.debug then
    M.debug = true
    local autocmds = require("ime-switch.autocmds")
    autocmds.debug = true
    local macos = require("ime-switch.backends.macos")
    macos.debug = true
  end
  
  -- Load autocmds
  local ok, autocmds = pcall(require, "ime-switch.autocmds")
  if ok and autocmds and autocmds.setup then
    autocmds.setup()
  end
  
  -- Create user commands for debugging
  vim.api.nvim_create_user_command("ImeSwitchInfo", function()
    local platform = require("ime-switch.platform")
    local state = require("ime-switch.state")
    print("=== IME Switch Info ===")
    print("Platform: " .. tostring(platform.os_name))
    print("Current IME: " .. tostring(platform.get()))
    print("Saved Insert IME: " .. tostring(state.get_saved_ime()))
    print("Saved Cmdline IME: " .. tostring(state.get_before_cmdline()))
  end, {})
  
  vim.api.nvim_create_user_command("ImeSwitchToggle", function()
    local platform = require("ime-switch.platform")
    local current = platform.get()
    print("Current IME: " .. tostring(current))
    local result = platform.set_to_english()
    print("set_to_english result: " .. tostring(result))
    print("New IME: " .. tostring(platform.get()))
  end, {})
  
  vim.api.nvim_create_user_command("ImeSwitchDebug", function()
    M.debug = not M.debug
    local autocmds = require("ime-switch.autocmds")
    local macos = require("ime-switch.backends.macos")
    autocmds.debug = M.debug
    macos.debug = M.debug
    print("IME Switch debug mode: " .. tostring(M.debug))
  end, {})
end

return M