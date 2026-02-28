-- macOS IME backend using macism
local M = {}

-- Debug mode
M.debug = false

local function log(msg)
  if M.debug then
    vim.notify("[ime-switch] " .. msg, vim.log.levels.INFO)
  end
end

-- Check if macism is available
local macism_path = vim.fn.executable("macism") == 1 and "macism" or "/Users/cp/.bin/macism"

local function is_english_ime(name)
  if not name then return false end
  return name:find("ABC", 1, true) or
         name:find("U%.S%.", 1, true) or
         name:find("American", 1, true) or
         name:find("keylayout", 1, true)
end

-- Get current input method
function M.get()
  local result = vim.fn.system(macism_path)
  if vim.v.shell_error == 0 then
    return vim.trim(result)
  end
  return nil
end

-- Set input method by name
function M.set(ime_name)
  if not ime_name then return false end
  
  local current = M.get()
  log("set() current: " .. tostring(current) .. ", target: " .. tostring(ime_name))
  
  -- Already at target
  if current and (current == ime_name or current:find(ime_name, 1, true)) then
    log("Already at target IME")
    return true
  end
  
  -- Use macism to switch
  local cmd = macism_path .. " " .. ime_name
  vim.fn.system(cmd)
  
  if vim.v.shell_error == 0 then
    vim.wait(50)
    log("Switched to: " .. tostring(M.get()))
    return true
  end
  
  log("Failed to switch, exit code: " .. vim.v.shell_error)
  return false
end

-- Switch to English input method
function M.set_to_english()
  local current = M.get()
  log("set_to_english() current: " .. tostring(current))
  
  -- Already English
  if is_english_ime(current) then
    log("Already English IME")
    return true
  end
  
  -- Use ABC as default English
  return M.set("com.apple.keylayout.ABC")
end

return M