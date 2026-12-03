return {
	{
		"Beargruug/xls-viewer.nvim",
		lazy = false,
		opts = {
			python_cmd = vim.fn.exepath("python"),
			filetypes = { "xls", "xlsx", "xlsm", "csv", "tsv" },
			max_column_width = 50,
			min_column_width = 3,
			padding = 2,
			page_size = 500,
			type_indicators = true,
			async = true,
			quit_on_close = false,
		},
	},
}
