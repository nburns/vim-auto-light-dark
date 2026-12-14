# vim-auto-light-dark

Makes vim track macOS's Appearance mode. When the mode changes this plugin will
call a user defined hook to change vim settings for light or dark color schemes.

When running on another OS falls back to changing the color mode to dark at 5 PM.


<img src="https://github.com/nburns/vim-auto-light-dark/wiki/images/change.gif" alt="Appearance Mode Changing"/>

## Installation

### Vundle
```vim
Plugin 'nburns/vim-auto-light-dark'
```

## Setup
In your `~/.vimrc` define 2 functions, one for light mode and one for dark mode.
On startup, and when a change is detected, the function corresponding to the
current color mode will be called. The startup check runs before the first
screen is drawn (capped at 0.5s), so vim opens in the right colors; later
checks run in the background every `g:auto_light_dark_update_ms` (default 10s).

```vim
function DarkMode()
    colorscheme solarized8_high
    set background=dark
    let g:lightline = { 'colorscheme': 'solarized' }
endfunction

function LightMode()
    colorscheme bbedit
    set background=light
    let g:lightline = { 'colorscheme': 'PaperColor' }
endfunction
```
