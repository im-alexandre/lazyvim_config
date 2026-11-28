-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.linespace = 8

vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"
vim.opt.fileencodings = { "utf-8", "ucs-bom", "latin1" }

vim.opt.fileformat = "unix"
vim.opt.fileformats = { "unix", "dos" }

vim.opt.shadafile = "NONE"
-- views can only be fully collapsed with the global statusline
vim.opt.laststatus = 3
vim.opt.autoread = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.swapfile = false
-- Margm compacta com numeros e uma coluna para indicadores.
vim.opt.numberwidth = 2
vim.opt.statuscolumn = ""
vim.opt.signcolumn = "auto"
-- Spellcheck desligado por padrão; <leader>us liga quando precisar
vim.opt.spell = false

vim.opt.spelllang = { "en", "pt" }
vim.g.lazyvim_picker = "snacks"

-- Recarrega periodicamente arquivos alterados externamente
vim.opt.updatetime = 1250
vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI", "FocusGained" }, {
	callback = function()
		pcall(vim.cmd, "checktime")
	end,
})
