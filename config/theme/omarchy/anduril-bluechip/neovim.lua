return {
  {
    "omacom/aether.nvim",
    branch = "v3",
    name = "aether",
    priority = 1000,
    opts = {
      colors = {
        bg = "#0a0b0c",
        dark_bg = "#060707",
        darker_bg = "#020202",
        lighter_bg = "#1a1c1e",

        fg = "#d6d4cd",
        dark_fg = "#77787a",
        light_fg = "#e4e2dc",
        bright_fg = "#efeeea",
        muted = "#4d4f52",

        red = "#d8414f",
        yellow = "#ba9f80",
        orange = "#d08a55",
        green = "#8fa67a",
        cyan = "#3fa9d6",
        blue = "#3d7bff",
        magenta = "#8f8fc4",
        brown = "#7d6a55",

        bright_red = "#f05d6b",
        bright_yellow = "#dff140",
        bright_green = "#a9c492",
        bright_cyan = "#6fc6ec",
        bright_blue = "#7aa5ff",
        bright_magenta = "#ababde",

        accent = "#3d7bff",
        cursor = "#efeeea",
        foreground = "#d6d4cd",
        background = "#0a0b0c",
        selection = "#12254d",
        selection_foreground = "#efeeea",
        selection_background = "#12254d",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "aether",
    },
  },
}
