return {
	"rose-pine/neovim",
	name = "rose-pine",
	lazy = false,
	priority = 1000,
	config = function()
		require("rose-pine").setup({
			variant = "moon",
			dark_variant = "moon",
			styles = {
				bold = true,
				italic = false,
				transparency = false,
			},
		})
		vim.cmd.colorscheme("rose-pine-moon")
	end,
}
