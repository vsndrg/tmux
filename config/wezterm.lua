local wezterm = require 'wezterm'
return {
  font = wezterm.font('JetBrainsMono Nerd Font Mono', { weight = 'DemiBold' }),
  font_size = 13.0,
  harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' },
  window_padding = { left = 10, right = 10, top = '0.5cell', bottom = 8 },
  hide_tab_bar_if_only_one_tab = true,
  colors = {
    foreground = '#cdd6f4',
    background = '#282828',
    cursor_bg   = '#f5e0dc',
    cursor_fg   = '#282828',
    cursor_border = '#f5e0dc',
    selection_fg = '#cdd6f4',
    selection_bg = '#585b70',
    ansi = {
      '#45475a', -- black   (Ansi 0)
      '#f38ba8', -- red     (Ansi 1)
      '#a6e3a1', -- green   (Ansi 2)
      '#f9e2af', -- yellow  (Ansi 3)
      '#5d7db4', -- blue    (Ansi 4)
      '#f5c2e7', -- magenta (Ansi 5)
      '#94e2d5', -- cyan    (Ansi 6)
      '#a6adc8', -- white   (Ansi 7)
    },
    brights = {
      '#585b70', -- bright black   (Ansi 8)
      '#f37799', -- bright red     (Ansi 9)
      '#89d88b', -- bright green   (Ansi 10)
      '#ebd391', -- bright yellow  (Ansi 11)
      '#74a8fc', -- bright blue    (Ansi 12)
      '#f2aede', -- bright magenta (Ansi 13)
      '#6bd7ca', -- bright cyan    (Ansi 14)
      '#bac2de', -- bright white   (Ansi 15)
    },
  },
}
