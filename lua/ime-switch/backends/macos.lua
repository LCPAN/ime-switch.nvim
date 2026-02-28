-- macOS IME backend
-- Uses defaults read for getting IME, and keyboard shortcut for switching
local M = {}

-- Debug mode (set to true to enable logging)
M.debug = false

local function log(msg)
  if M.debug then
    vim.notify("[ime-switch] " .. msg, vim.log.levels.INFO)
  end
end

-- Check if current IME is English
local function is_english_ime(name)
  if not name then return false end
  return name:find("ABC", 1, true) or
         name:find("U%.S%.", 1, true) or
         name:find("American", 1, true) or
         name:find("keylayout", 1, true) or
         name:find("com%.apple%.keylayout", 1, true)
end

-- Get current input method
function M.get()
  local cmd = [[defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleCurrentKeyboardLayoutInputSourceID 2>/dev/null]]
  local result = vim.fn.system(cmd)
  if vim.v.shell_error == 0 then
    return vim.trim(result)
  end
  return nil
end

-- Toggle input method using keyboard shortcut
-- Returns true if toggle was executed (not necessarily successful)
local function toggle_ime()
  -- Try multiple methods
  
  -- Method 1: Use Ctrl+Space (most common)
  local cmd = [[osascript -e 'tell application "System Events" to keystroke " " using control down' 2>/dev/null]]
  local result = vim.fn.system(cmd)
  
  if vim.v.shell_error ~= 0 then
    -- Method 2: Use key code 49 (Space) with control
    cmd = [[osascript -e 'tell application "System Events" to key code 49 using control down' 2>/dev/null]]
    result = vim.fn.system(cmd)
  end
  
  return vim.v.shell_error == 0
end

-- Set input method by name (on macOS, this toggles until we reach the target)
function M.set(target_ime)
  if not target_ime then return false end
  
  local current = M.get()
  log("set() current: " .. tostring(current) .. ", target: " .. tostring(target_ime))
  
  -- Already at target
  if current and (current == target_ime or current:find(target_ime, 1, true)) then
    log("Already at target IME")
    return true
  end
  
  -- For macOS, we can only toggle, so try to reach the target
  -- Maximum 5 toggles to avoid infinite loop
  for i = 1, 5 do
    toggle_ime()
    vim.wait(100)
    
    current = M.get()
    log("After toggle " .. i .. ": " .. tostring(current))
    
    if current and (current == target_ime or current:find(target_ime, 1, true)) then
      return true
    end
  end
  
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
  
  -- Toggle until we get English
  for i = 1, 5 do
    toggle_ime()
    vim.wait(100)
    
    current = M.get()
    log("After toggle " .. i .. ": " .. tostring(current))
    
    if is_english_ime(current) then
      log("Switched to English IME")
      return true
    end
  end
  
  log("Failed to switch to English IME")
  return false
end

return M