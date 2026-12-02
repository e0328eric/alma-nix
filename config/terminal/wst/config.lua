return {
  profiles = {
    fish = {
      name = "fish",
      shell = "fish",
      starting_directory = "~",
    },
  },

  font_family = "D2KodingLigature Nerd Font Mono",
  font_size = 13,
  font_ligatures = true,
  window_opacity = 0.8,

  colors = {
    primary = { foreground = "#bdbdbd", background = "#080808" },
    cursor = { text = "#080808", cursor = "#9e9e9e" },
    selection = { text = "#080808", background = "#b2ceee" },
    normal = {
      black = "#323437", red = "#ff5454", green = "#8cc85f", yellow = "#e3c78a",
      blue = "#80a0ff", magenta = "#cf87e8", cyan = "#79dac8", white = "#c6c6c6",
    },
    bright = {
      black = "#949494", red = "#ff5189", green = "#36c692", yellow = "#c6c684",
      blue = "#74b2ff", magenta = "#ae81ff", cyan = "#85dc85", white = "#e4e4e4",
    },
  },
  close_on_exit = true,

  keybindings = {
    copy = "Ctrl+Shift+C",
    paste = { "Ctrl+Shift+V", "Shift+Insert" },
    zoom_in = { "Ctrl+Equal", "Ctrl+Shift+Equal" },
    zoom_out = "Ctrl+Minus",
    reset_zoom = "Ctrl+0",
    scroll_line_up = "Alt+Up",
    scroll_line_down = "Alt+Down",
    new_tab = {
      "Ctrl+Shift+T", -- use the current default profile
      { key = "Ctrl+Shift+1", profile = "fish" },
    },
    close_tab = "Ctrl+Shift+W",
    next_tab = "Ctrl+Tab",
    previous_tab = "Ctrl+Shift+Tab",
    split_horizontal = { -- top/bottom
      "Ctrl+Shift+O", -- inherit the focused pane's profile
      { key = "Ctrl+Alt+O", profile = "fish" },
    },
    split_vertical = { -- left/right
      "Ctrl+Shift+E", -- inherit the focused pane's profile
      { key = "Ctrl+Alt+E", profile = "fish" },
    },
    close_pane = "Ctrl+Shift+X",
    next_pane = "Alt+PageDown",
    previous_pane = "Alt+PageUp",
    focus_pane_left = "Ctrl+Alt+Left",
    focus_pane_right = "Ctrl+Alt+Right",
    focus_pane_up = "Ctrl+Alt+Up",
    focus_pane_down = "Ctrl+Alt+Down",
    close_window = "Ctrl+Shift+Q",
    -- scroll_page_up = false, -- disable this action's keyboard shortcuts
    -- scroll_page_down = {}, -- an empty array also disables an action
  },
}
