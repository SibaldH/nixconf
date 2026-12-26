-- Code snippet images via `snip` (modules/packages/snip.nix, a silicon wrapper).
-- :Snip renders the whole buffer, :'<,'>Snip a range. The PNG lands in
-- ~/Pictures/Snippets and on the clipboard. Line numbers match the file.

--- Drop the indentation every non-blank line shares, then expand tabs.
local function tidy(lines)
	local common
	for _, l in ipairs(lines) do
		if l:match("%S") then
			local ws = l:match("^%s*")
			if not common then
				common = ws
			else
				local i = 0
				while i < #common and i < #ws and common:sub(i + 1, i + 1) == ws:sub(i + 1, i + 1) do
					i = i + 1
				end
				common = common:sub(1, i)
			end
		end
	end
	local tab = string.rep(" ", vim.bo.tabstop)
	local out = {}
	for i, l in ipairs(lines) do
		if common and l:sub(1, #common) == common then
			l = l:sub(#common + 1)
		end
		out[i] = l:gsub("\t", tab)
	end
	return out
end

local function snip(opts)
	local first, last = opts.line1, opts.line2
	local lines = tidy(vim.api.nvim_buf_get_lines(0, first - 1, last, false))

	local name = vim.fn.expand("%:t")
	local ext = vim.fn.expand("%:e")
	local lang = ext ~= "" and ext or vim.bo.filetype
	local cmd = { "snip", "-L", tostring(first), "-t", name }
	if lang ~= "" then
		vim.list_extend(cmd, { "-l", lang })
	end
	-- :Snip -n  /  :Snip -w ... : pass extra snip flags through
	vim.list_extend(cmd, opts.fargs)

	vim.system(cmd, { stdin = table.concat(lines, "\n") .. "\n", text = true }, function(res)
		vim.schedule(function()
			if res.code == 0 then
				vim.notify("Snippet copied: " .. vim.trim(res.stdout), vim.log.levels.INFO)
			else
				vim.notify("snip failed: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
			end
		end)
	end)
end

vim.api.nvim_create_user_command("Snip", snip, {
	range = "%",
	nargs = "*",
	desc = "Render code to an image (snip)",
})

vim.keymap.set("n", "<leader>S", "<cmd>%Snip<cr>", { desc = "Snippet image of buffer" })
vim.keymap.set("x", "<leader>S", ":Snip<cr>", { desc = "Snippet image of selection", silent = true })
