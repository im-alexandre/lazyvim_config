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
					python = {
						command = { "ipython", "--no-autoindent" },
						format = common.bracketed_paste_python,
						block_dividers = { "# %%", "#%%" },
					},
				},
				-- IPython num split vertical à direita, ocupando 40% da largura
				repl_open_cmd = view.split.vertical.botright(0.4),
			},
			keymaps = {
				toggle_repl = "<space>I", -- abre/fecha o IPython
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
