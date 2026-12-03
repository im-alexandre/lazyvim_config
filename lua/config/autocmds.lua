-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- Auto update da config do LazyVim
-- AUTOCMD: Git pull no config; se atualizou, roda :MasonInstallFromFile

vim.api.nvim_create_autocmd("BufReadPost", {
	pattern = { "[stdin]" },
	callback = function()
		vim.bo.filetype = "diff"
		vim.opt.foldmethod = "diff"
	end,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = { "*.j2", "*.jinja2", "*.jinja" },
	callback = function()
		vim.bo.filetype = "htmldjango"
	end,
})
vim.api.nvim_command('command! CiQuote execute "normal ci" | :stopinsert"')

-- Dicionários de spell ficam em stdpath("data")/site/spell. Não baixe arquivos
-- durante a inicialização: além de atrasar o editor, uma falha causava tentativas
-- repetidas em toda abertura. Instale pt.utf-8.spl uma vez nesse diretório.
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		pcall(function()
			for _, c in ipairs(vim.lsp.get_clients()) do
				pcall(vim.lsp.stop_client, c.id, true) -- force
			end
		end)
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function()
		vim.bo.fileencoding = "utf-8"
		vim.bo.fileformat = "unix"
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "DiffviewFiles", "DiffviewFileHistory" },
	callback = function()
		vim.wo.wrap = true
		vim.wo.linebreak = true
		vim.wo.breakindent = true
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "markdown.mdx" },
	callback = function(event)
		vim.b[event.buf].autoformat = false
	end,
	desc = "Desativa o autoformat ao salvar Markdown",
})
