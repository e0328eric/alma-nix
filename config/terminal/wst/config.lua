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
  window_opacity = 0.75,

  colors = {
    primary = { foreground = "#d9d7ce", background = "#161616" },
    cursor = { text = "#080808", cursor = "#ffcc66" },
    selection = { text = "#080808", background = "#343f4c" },
    normal = {
      black = "#191e2a", red = "#ed8274", green = "#a6cc70", yellow = "#fad07b",
      blue = "#6dcbfa", magenta = "#cfbafa", cyan = "#90e1c6", white = "#c7c7c7",
    },
    bright = {
      black = "#686868", red = "#f28779", green = "#bae67e", yellow = "#ffd580",
      blue = "#73d0ff", magenta = "#d4bfff", cyan = "#95e6cb", white = "#ffffff",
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
