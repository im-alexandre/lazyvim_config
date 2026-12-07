-- nvimlib.lua: carrega as funções puras do Neovim (vim.inspect, vim.tbl_*, vim.split, vim.iter...)
-- e faz o print mostrar tabelas formatadas com vim.inspect.
-- Usado pelo lua.exe (via .lua_init.lua) e pelo kernel xeus-lua (via require("nvimlib")).

-- O Neovim roda em LuaJIT (Lua 5.1), e alguns módulos dele ainda usam
-- table.maxn, que não existe mais no Lua 5.4.
if not table.maxn then
	function table.maxn(t)
		local max = 0
		for k in pairs(t) do
			if type(k) == "number" and k > max then
				max = k
			end
		end
		return max
	end
end

-- O shared.lua mudou de lugar entre versões do Neovim
local ok = pcall(require, "vim._core.shared") or pcall(require, "vim.shared")
if not ok then
	error("Lib do Neovim não encontrada. Confira o LUA_PATH: " .. package.path)
end

vim.inspect = require("vim.inspect")
vim.iter = require("vim.iter")

-- Evita embrulhar o print duas vezes se o módulo for recarregado
if not _G.__print_original then
	_G.__print_original = print

	function print(...)
		local args = table.pack(...)
		for i = 1, args.n do
			if type(args[i]) == "table" then
				args[i] = vim.inspect(args[i])
			end
		end
		_G.__print_original(table.unpack(args, 1, args.n))
	end
end

return vim
