-- Cross-platform treesitter helpers (Linux, NixOS, Windows).
--
-- nvim-treesitter (main) builds parsers locally with the tree-sitter CLI and a
-- C compiler. Where that is impossible, or where the OS refuses to load the
-- built library (Windows Smart App Control blocks every unsigned, unknown DLL),
-- buffers fall back to Vim's regex syntax highlighting instead of showing
-- plain text.
local M = {}

local is_windows = vim.fn.has("win32") == 1

local function smart_app_control_on()
	local out = vim.fn.system({
		"reg",
		"query",
		[[HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy]],
		"/v",
		"VerifiedAndReputablePolicyState",
	})
	-- 0 = off, 1 = on, 2 = evaluation (evaluation does not block)
	return vim.v.shell_error == 0 and out:match("REG_DWORD%s+0x1%f[%X]") ~= nil
end

--- Why parsers cannot be built/loaded here, or nil when they can. Cached.
---@return string?
function M.build_blocked()
	if vim.g.ts_build_blocked == nil then
		local reason = false
		if vim.fn.executable("tree-sitter") == 0 then
			reason = "tree-sitter CLI not found"
		elseif is_windows and vim.fn.executable(vim.env.CC or "gcc") == 0 then
			reason = "no C compiler (gcc) found"
		elseif is_windows and smart_app_control_on() then
			reason = "Windows Smart App Control blocks locally built parsers"
		end
		vim.g.ts_build_blocked = reason
	end
	return vim.g.ts_build_blocked or nil
end

--- Windows: tree-sitter looks for cl.exe (Visual Studio) by default; use MinGW gcc.
function M.setup_compiler()
	if is_windows and not vim.env.CC and vim.fn.executable("gcc") == 1 then
		vim.env.CC = "gcc"
	end
end

--- Treesitter highlight + indent for a buffer, or regex syntax if no parser loads.
---@param buf integer
function M.attach(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	local ft = vim.bo[buf].filetype
	if ft == "" then
		return
	end
	if pcall(vim.treesitter.start, buf) then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	elseif vim.bo[buf].syntax == "" then
		vim.bo[buf].syntax = ft
	end
end

return M
