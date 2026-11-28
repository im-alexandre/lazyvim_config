local M = {}

local arquivo_salvo = vim.fn.stdpath("config") .. "/tema.json"
local padrao = { nome = "tokyonight-day", background = "light" }

local function aplicar(tema)
	vim.o.background = tema.background
	vim.cmd.colorscheme(tema.nome)
end

local function salvar()
	local tema = { nome = vim.g.colors_name, background = vim.o.background }
	if vim.fn.writefile({ vim.json.encode(tema) }, arquivo_salvo) ~= 0 then
		vim.notify("Não foi possível salvar o tema em " .. arquivo_salvo, vim.log.levels.ERROR)
		return
	end
	vim.notify("Tema salvo: " .. tema.nome)
end

-- Aplica o tema persistido; usa o padrão se não houver ou se ele tiver sido removido
function M.carregar()
	local ok = pcall(function()
		aplicar(vim.json.decode(vim.fn.readfile(arquivo_salvo)[1]))
	end)
	if not ok then
		aplicar(padrao)
	end
end

-- Menu com preview ao navegar: <CR> persiste o tema, <Esc> volta ao anterior
function M.escolher()
	local vimruntime = vim.fs.normalize(vim.env.VIMRUNTIME)
	local atual = vim.g.colors_name

	Snacks.picker.colorschemes({
		-- ignora os temas que vêm com o Neovim
		transform = function(item)
			return not vim.startswith(vim.fs.normalize(item.file), vimruntime)
		end,
		-- abre o menu já posicionado no tema atual
		on_show = function(picker)
			for i, item in ipairs(picker:items()) do
				if item.text == atual then
					picker.list:view(i)
					break
				end
			end
		end,
		confirm = function(picker, item)
			if item then
				-- impede o preview de restaurar o tema anterior ao fechar
				picker.preview.state.colorscheme = nil
			end
			picker:close()
			if item then
				vim.schedule(function()
					vim.cmd.colorscheme(item.text)
					salvar()
				end)
			end
		end,
	})
end

return M
