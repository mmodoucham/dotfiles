-- Colorscheme plugins for the theme registry. All four are installed lazily
-- so that theme-switch can pick any of them at startup.
-- Active scheme is set by lua/plugins/active-theme.lua (auto-generated).
return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000,
		opts = {
			flavour = "mocha",
			transparent_background = false,
			integrations = {
				gitsigns = true,
				indent_blankline = { enabled = true },
				mason = true,
				telescope = { enabled = true },
				which_key = true,
				native_lsp = { enabled = true },
			},
		},
	},
	{ "rose-pine/neovim", name = "rose-pine", lazy = false, priority = 1000 },
	{ "folke/tokyonight.nvim", lazy = false, priority = 1000, opts = { style = "moon" } },
	{ "rebelot/kanagawa.nvim", lazy = false, priority = 1000 },
}
