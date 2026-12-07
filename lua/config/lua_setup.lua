-- Setup único do ambiente Lua standalone (Windows): ~/.lua, ~/.lua_init.lua,
-- variáveis LUA_PATH/LUA_INIT e o env conda "lua" com o kernel xlua (xeus-lua).
-- Roda na primeira abertura do nvim; o marcador só é gravado se tudo der certo.
-- Para refazer: :LuaEnvSetup (ou apagar o marcador em stdpath("data")).
local M = {}

local src = vim.fn.stdpath("config") .. "/lua_env"
local marker = vim.fn.stdpath("data") .. "/lua_env_setup.done"
local home = vim.uv.os_homedir()

local function log(msg, level)
	vim.schedule(function()
		vim.notify("[lua_setup] " .. msg, level or vim.log.levels.INFO)
	end)
end

local function copy(from, to)
	vim.fn.mkdir(vim.fn.fnamemodify(to, ":h"), "p")
	local ok, err = vim.uv.fs_copyfile(from, to)
	if not ok then
		error("copia " .. from .. " -> " .. to .. ": " .. tostring(err))
	end
end

local function set_user_env(name, value)
	local ps = ("[Environment]::SetEnvironmentVariable('%s', '%s', 'User')"):format(name, (value:gsub("'", "''")))
	local out = vim.fn.system({ "powershell", "-NoProfile", "-Command", ps })
	if vim.v.shell_error ~= 0 then
		error("variável " .. name .. ": " .. out)
	end
end

local function install_files()
	copy(src .. "/nvimlib.lua", home .. "/.lua/nvimlib.lua")
	copy(src .. "/lua_console.py", home .. "/.lua/lua_console.py")
	copy(src .. "/lua_init.lua", home .. "/.lua_init.lua")

	local rt = vim.env.VIMRUNTIME:gsub("/", "\\")
	local lua_path = table.concat({
		home .. "\\.lua\\?.lua",
		rt .. "\\lua\\?.lua",
		rt .. "\\lua\\?\\init.lua;;",
	}, ";")
	set_user_env("LUA_PATH", lua_path)
	set_user_env("LUA_INIT", "@" .. home .. "\\.lua_init.lua")
	return lua_path
end

-- Ajusta o kernel xlua para enxergar o nvimlib e as libs do runtime do Neovim.
local function patch_kernel(env_prefix, lua_path)
	local kfile = env_prefix .. "/share/jupyter/kernels/xlua/kernel.json"
	local f = assert(io.open(kfile, "r"))
	local spec = vim.json.decode(f:read("*a"))
	f:close()
	spec.env = vim.tbl_extend("force", spec.env or {}, { LUA_PATH = lua_path })
	f = assert(io.open(kfile, "w"))
	f:write(vim.json.encode(spec))
	f:close()
end

local function conda_run(args, cb)
	vim.system(vim.list_extend({ "conda" }, args), { text = true }, vim.schedule_wrap(cb))
end

function M.run()
	if vim.fn.executable("conda") == 0 then
		return log("conda não encontrado no PATH; setup adiado para a próxima abertura.", vim.log.levels.WARN)
	end
	local ok, lua_path = pcall(install_files)
	if not ok then
		return log("falha ao copiar arquivos: " .. tostring(lua_path), vim.log.levels.ERROR)
	end

	local function finish()
		conda_run({ "run", "-n", "lua", "python", "-c", "import sys;print(sys.prefix)" }, function(r)
			if r.code ~= 0 then
				return log("env 'lua' indisponível: " .. (r.stderr or ""), vim.log.levels.ERROR)
			end
			local prefix = vim.trim(r.stdout):gsub("\\", "/")
			local pok, err = pcall(patch_kernel, prefix, lua_path)
			if not pok then
				return log("kernel xlua: " .. tostring(err), vim.log.levels.ERROR)
			end
			vim.fn.writefile({ os.date("%Y-%m-%d %H:%M:%S") }, marker)
			log("ambiente Lua configurado (env conda 'lua', kernel xlua, LUA_PATH/LUA_INIT).")
		end)
	end

	conda_run({ "run", "-n", "lua", "python", "-c", "pass" }, function(r)
		if r.code == 0 then
			return finish()
		end
		log("criando env conda 'lua' (pode demorar)...")
		conda_run({ "env", "create", "-y", "-n", "lua", "-f", src .. "/environment.yml" }, function(c)
			if c.code ~= 0 then
				return log("conda env create falhou: " .. (c.stderr or ""), vim.log.levels.ERROR)
			end
			finish()
		end)
	end)
end

if vim.fn.has("win32") == 1 then
	vim.api.nvim_create_user_command("LuaEnvSetup", M.run, { desc = "Refaz o setup do ambiente Lua/xlua" })
	if vim.fn.filereadable(marker) == 0 then
		vim.api.nvim_create_autocmd("VimEnter", {
			once = true,
			callback = function()
				vim.defer_fn(M.run, 500)
			end,
		})
	end
end

return M
