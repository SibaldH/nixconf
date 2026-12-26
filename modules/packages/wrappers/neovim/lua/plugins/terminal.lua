-- Floating terminal: <leader>tt shows or hides it (from the shell, <C-\><C-n> first).
-- Normal mode only: a terminal-mode <leader> map would delay every space typed.
-- The shell keeps running while hidden; `exit` in it closes it for good.

local term = { buf = nil, win = nil }

local function open_float()
	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	term.win = vim.api.nvim_open_win(term.buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		border = "rounded",
		title = " terminal ",
		title_pos = "center",
	})
end

local function toggle()
	if term.win and vim.api.nvim_win_is_valid(term.win) then
		vim.api.nvim_win_hide(term.win)
		term.win = nil
		return
	end

	local fresh = not (term.buf and vim.api.nvim_buf_is_valid(term.buf))
	if fresh then
		term.buf = vim.api.nvim_create_buf(false, true)
	end
	open_float()
	if fresh then
		vim.fn.jobstart(vim.o.shell, {
			term = true,
			on_exit = function()
				if term.win and vim.api.nvim_win_is_valid(term.win) then
					vim.api.nvim_win_close(term.win, true)
				end
				if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
					vim.api.nvim_buf_delete(term.buf, { force = true })
				end
				term.buf, term.win = nil, nil
			end,
		})
	end
	vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>tt", toggle, { desc = "Toggle floating terminal" })
