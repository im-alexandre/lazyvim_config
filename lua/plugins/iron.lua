return {
	"Vigemus/iron.nvim",
	config = function()
		local iron = require("iron.core")
		local view = require("iron.view")
		local common = require("iron.fts.common")

		iron.setup({
			config = {
				scratch_repl = true,
				repl_definition = {
					lua = {
						command = {
							vim.fn.expand("~/AppData/Local/anaconda3/envs/lua/Scripts/jupyter.exe"),
							"console",
							"--kernel",
							"xlua",
						},
						format = require("iron.fts.common").bracketed_paste,
						block_dividers = { "-- %%", "--%%" },
					},
					python = {
						command = { "ipython", "--no-autoindent" },
						format = common.bracketed_paste_python,
						block_dividers = { "# %%", "#%%" },
					},
					-- Shell scripts: o Neovim pode marcar o arquivo como sh, bash ou zsh
					sh = {
						command = { "bash" },
						block_dividers = { "# %%", "#%%" },
					},
					bash = {
						command = { "bash" },
						block_dividers = { "# %%", "#%%" },
					},
					zsh = {
						command = { "zsh" },
						block_dividers = { "# %%", "#%%" },
					},
					-- PowerShell
					ps1 = {
						command = { vim.g.power, "-NoLogo" },
						block_dividers = { "# %%", "#%%" },
					},
				},
				-- REPL num split vertical à direita, ocupando 40% da largura
				repl_open_cmd = view.split.botright(0.4),
				-- repl_open_cmd = "vertical botright 80 split",
			},
			keymaps = {
				toggle_repl = "<space>rr", -- abre/fecha o REPL
				restart_repl = "<space>rR",
				visual_send = "<space>sc", -- manda a seleção visual
				send_motion = "<space>sc", -- manda um motion (ex: <space>sc + ip)
				send_line = "<space>sl",
				send_paragraph = "<space>sp",
				send_until_cursor = "<space>su",
				send_file = "<space>sf",
				send_code_block = "<space>sb", -- bloco entre "# %%"
				send_code_block_and_move = "<space>sn",
				interrupt = "<space>s<space>", -- Ctrl+C no REPL
				exit = "<space>sq",
				clear = "<space>cl",
			},
			highlight = { italic = true },
			ignore_blank_lines = true,
		})
	end,
}
