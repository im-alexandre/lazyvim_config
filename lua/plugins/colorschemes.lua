return {
	{
		"ellisonleao/gruvbox.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			transparent_mode = false, -- 🔥 ativa modo transparente do próprio gruvbox
			contrast = "hard", -- opções: "hard", "medium", "soft"
			config = function()
				vim.o.background = "dark"
				vim.cmd.colorscheme("gruvbox")
			end,
		},
	},
	{ "projekt0n/github-nvim-theme", priority = 1000 },

	{ "miikanissi/modus-themes.nvim", lazy = false, priority = 1000 },

	{ "catppuccin/nvim", name = "catppuccin", lazy = false, priority = 1000 },
}
