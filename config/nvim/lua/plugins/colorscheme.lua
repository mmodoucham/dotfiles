return {
	"catppuccin/nvim",
	name = "catppuccin",
	priority = 1000,
	config = function()
		require("catppuccin").setup({
			flavour = "macchiato",
			transparent_background = false,
			no_italic = false,
			no_bold = false,
			integrations = {
				gitsigns = true,
				indent_blankline = { enabled = true },
				mason = true,
				telescope = { enabled = true },
				which_key = true,
				native_lsp = {
					enabled = true,
				},
			},
			compile_path = vim.fn.stdpath("cache") .. "/catppuccin",
		})
	vim.cmd.colorscheme "catppuccin"
end,
}
