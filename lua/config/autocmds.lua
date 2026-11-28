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

-- Função para garantir que o dicionário PT-BR exista
local function ensure_pt_spell()
	-- 1. Define os caminhos e URLs
	local spell_dir = vim.fn.stdpath("data") .. "/site/spell"
	local spl_url = "http://ftp.vim.org/vim/runtime/spell/pt.utf-8.spl"
	local sug_url = "http://ftp.vim.org/vim/runtime/spell/pt.utf-8.sug"
	local spl_dest = spell_dir .. "/pt.utf-8.spl"
	local sug_dest = spell_dir .. "/pt.utf-8.sug"

	-- 2. Verifica se o arquivo principal já existe
	if vim.fn.filereadable(spl_dest) == 1 then
		return -- Já está instalado, não faz nada
	end

	-- 3. Notifica o usuário que o download vai começar
	vim.notify(
		"Dicionário PT-BR não encontrado.\nBaixando arquivos de spellcheck...",
		vim.log.levels.INFO,
		{ title = "Configuração Automática" }
	)

	-- 4. Cria a estrutura de pastas (mkdir -p)
	vim.fn.mkdir(spell_dir, "p")

	-- 5. Função auxiliar para baixar usando curl
	local function download(url, dest)
		-- O comando curl -fLo baixa seguindo redirects e falha silenciosamente se der erro 404
		-- shellescape garante que funcione mesmo se o caminho tiver espaços no Windows
		local cmd = string.format("curl -fLo %s %s", vim.fn.shellescape(dest), vim.fn.shellescape(url))

		local result = vim.fn.system(cmd)

		if vim.v.shell_error ~= 0 then
			vim.notify("Falha ao baixar: " .. url, vim.log.levels.ERROR)
			return false
		end
		return true
	end

	-- 6. Executa os downloads
	local success_spl = download(spl_url, spl_dest)
	local success_sug = download(sug_url, sug_dest)

	if success_spl then
		vim.notify(
			"Dicionário PT-BR instalado com sucesso!\nReinicie o Neovim ou digite :mkspell",
			vim.log.levels.INFO,
			{ title = "Sucesso" }
		)

		-- Recarrega o idioma sem ligar o spellcheck
		vim.schedule(function()
			vim.opt.spelllang = { "en", "pt" } -- Usa 'pt' pois o arquivo é pt.utf-8.spl
		end)
	end
end

-- Executa a verificação na inicialização
ensure_pt_spell()

-- O LazyVim liga o spell em markdown, gitcommit etc.; mantém só o wrap
-- Este arquivo pode rodar antes ou depois dos padrões do LazyVim: cobre os dois casos
local function remove_wrap_spell()
	pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")
end
remove_wrap_spell()
vim.api.nvim_create_autocmd("User", {
	pattern = "LazyVimAutocmdsDefaults",
	callback = remove_wrap_spell,
})
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_wrap", { clear = true }),
	pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
	end,
})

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
