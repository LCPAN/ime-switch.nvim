# ime-switch.nvim

A Neovim plugin for automatically switching input methods between Insert/Normal/Cmdline modes.

## Installation

Using lazy.nvim:

```lua
{
  dir = vim.fn.stdpath("data") .. "/plugins/ime-switch.nvim",
  name = "ime-switch",
  config = function()
    require("ime-switch").setup()
  end,
}
```

## Requirements

- **macOS**: [macism](https://github.com/laishulu/macism) - Input method switcher
- **Linux**: fcitx5 / fcitx / ibus
- **Windows**: PowerShell

### Installing macism (macOS)

```bash
# Using Homebrew
brew install laishulu/homebrew-apps/macism

# Or download binary
curl -L https://github.com/laishulu/macism/releases/latest/download/macism -o /usr/local/bin/macism
chmod +x /usr/local/bin/macism
```

## Configuration

```lua
require("ime-switch").setup({
  debug = false,  -- Enable debug mode
})
```

## How It Works

| Event | Action |
|-------|--------|
| Enter Normal mode | Save current IME → Switch to English |
| Enter Insert mode | Restore saved IME |
| Enter Cmdline mode | Save current IME → Switch to English |
| Leave Cmdline mode | Restore saved IME |

## Commands

| Command | Description |
|---------|-------------|
| `:ImeSwitchInfo` | Show current IME status |
| `:ImeSwitchToggle` | Toggle between English/Chinese |
| `:ImeSwitchDebug` | Toggle debug mode |

## Platform Support

### macOS
- Uses `macism` for reliable IME switching
- Supports: ABC, U.S., Squirrel (Rime), Pinyin, etc.

### Linux
- Auto-detects: fcitx5, fcitx, ibus
- Uses `-remote` commands for switching

### Windows
- Uses PowerShell with `Get-WinUserLanguageList`
- Supports IME codes: 00000409 (US), 00000804 (Chinese)

## License

MIT