-- Arduino workflow on top of arduino-cli, so the day-to-day loop never
-- leaves nvim. Board and port live in a sketch.yaml next to the .ino:
--   default_fqbn: arduino:avr:uno
--   default_port: /dev/ttyACM0
-- :ArduinoAttach writes it for you from the boards that are plugged in.
--
-- Commands (keymaps are buffer-local to .ino files):
--   :ArduinoAttach        <leader>aa  pick port + board, write sketch.yaml
--   :ArduinoCompile       <leader>ac  compile; errors go to the quickfix list
--   :ArduinoUpload        <leader>au  compile + upload; frees the serial port
--                                     first and reopens the monitor after
--   :ArduinoMonitor [baud] <leader>am toggle the serial monitor
--                                     (baud: argument, vim.g.arduino_baud, 9600)

local M = {}

local SKETCH_FILES = { "sketch.yaml", "sketch.yml" }

--- Sketch directory for a buffer: the folder holding sketch.yaml, else the
--- folder of the file itself (arduino-cli's own notion of a sketch).
---@param buf? integer
---@return string
function M.sketch_dir(buf)
	buf = buf or 0
	return vim.fs.root(buf, SKETCH_FILES) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
end

--- Top-level keys of sketch.yaml (default_fqbn, default_port, ...).
---@param dir string
---@return table<string, string>
function M.sketch_config(dir)
	local conf = {}
	for _, name in ipairs(SKETCH_FILES) do
		local path = vim.fs.joinpath(dir, name)
		if vim.uv.fs_stat(path) then
			for line in io.lines(path) do
				local key, value = line:match("^([%w_]+):%s*(%S+)")
				if key then
					conf[key] = value
				end
			end
			break
		end
	end
	return conf
end

---@param dir? string
---@return string?
function M.fqbn(dir)
	return dir and M.sketch_config(dir).default_fqbn or nil
end

---------------------------------------------------------------------------
-- Terminal windows, one per role ("task" for uploads, "monitor")
---------------------------------------------------------------------------

---@type table<string, { buf: integer, job: integer }>
local terms = {}

local function term_alive(role)
	local t = terms[role]
	return t and vim.api.nvim_buf_is_valid(t.buf) and vim.fn.jobwait({ t.job }, 0)[1] == -1
end

local function term_close(role)
	local t = terms[role]
	terms[role] = nil
	if not t then
		return
	end
	pcall(vim.fn.jobstop, t.job)
	if vim.api.nvim_buf_is_valid(t.buf) then
		vim.api.nvim_buf_delete(t.buf, { force = true })
	end
end

---@param role string
---@param cmd string[]
---@param opts { cwd: string, insert?: boolean, on_exit?: fun(code: integer) }
local function term_open(role, cmd, opts)
	term_close(role)
	local prev_win = vim.api.nvim_get_current_win()

	local buf = vim.api.nvim_create_buf(false, true)
	vim.cmd("botright 12split")
	vim.api.nvim_win_set_buf(0, buf)
	vim.wo.number = false
	vim.wo.relativenumber = false
	vim.wo.signcolumn = "no"
	vim.wo.winfixheight = true

	local job = vim.fn.jobstart(cmd, {
		term = true,
		cwd = opts.cwd,
		on_exit = function(_, code)
			if opts.on_exit then
				vim.schedule(function()
					opts.on_exit(code)
				end)
			end
		end,
	})
	terms[role] = { buf = buf, job = job }
	vim.keymap.set("n", "q", function()
		term_close(role)
	end, { buffer = buf, desc = "Close" })

	if opts.insert then
		vim.cmd.startinsert()
	else
		vim.api.nvim_set_current_win(prev_win)
	end
end

---------------------------------------------------------------------------
-- Board / port selection
---------------------------------------------------------------------------

local function cli_json(args, cb)
	vim.system(vim.list_extend({ "arduino-cli" }, args), { text = true }, function(res)
		vim.schedule(function()
			if res.code ~= 0 then
				vim.notify("arduino-cli " .. args[1] .. " failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
				return
			end
			local ok, data = pcall(vim.json.decode, res.stdout)
			if ok then
				cb(data)
			end
		end)
	end)
end

--- Pick a port and board, then `arduino-cli board attach` them to the sketch.
---@param dir string
---@param done? fun()
function M.attach(dir, done)
	cli_json({ "board", "list", "--json" }, function(list)
		local ports = vim.tbl_filter(function(p)
			return p.port and p.port.protocol == "serial"
		end, list.detected_ports or {})
		if #ports == 0 then
			vim.notify("No serial boards found. Is it plugged in?", vim.log.levels.WARN)
			return
		end

		vim.ui.select(ports, {
			prompt = "Port",
			format_item = function(p)
				local board = p.matching_boards and p.matching_boards[1]
				return p.port.address .. "  " .. (board and board.name or p.port.protocol_label or "")
			end,
		}, function(port)
			if not port then
				return
			end

			local function finish(fqbn)
				local cmd = { "arduino-cli", "board", "attach", "-p", port.port.address, "-b", fqbn, dir }
				vim.system(cmd, { text = true }, function(res)
					vim.schedule(function()
						if res.code ~= 0 then
							vim.notify("board attach failed:\n" .. res.stderr, vim.log.levels.ERROR)
							return
						end
						vim.notify(("Attached %s on %s"):format(fqbn, port.port.address))
						-- the language server reads the board at startup
						if #vim.lsp.get_clients({ name = "arduino_language_server" }) > 0 then
							vim.cmd("lsp restart arduino_language_server")
						end
						if done then
							done()
						end
					end)
				end)
			end

			-- A board that identifies itself over USB needs no second question
			local matches = port.matching_boards or {}
			if #matches == 1 and matches[1].fqbn then
				return finish(matches[1].fqbn)
			end

			-- Clones with a generic USB-serial chip: choose from installed cores
			cli_json({ "board", "listall", "--json" }, function(all)
				vim.ui.select(all.boards or {}, {
					prompt = "Board",
					format_item = function(b)
						return b.name .. "  (" .. b.fqbn .. ")"
					end,
				}, function(board)
					if board then
						finish(board.fqbn)
					end
				end)
			end)
		end)
	end)
end

--- Run fn once the sketch has a board, attaching first if it has none.
local function with_board(fn)
	local dir = M.sketch_dir()
	if M.fqbn(dir) then
		return fn(dir)
	end
	vim.notify("No board set for this sketch yet; pick one", vim.log.levels.INFO)
	M.attach(dir, function()
		fn(dir)
	end)
end

---------------------------------------------------------------------------
-- Compile / upload / monitor
---------------------------------------------------------------------------

local compiling = false

--- Compile in the background. Compiler errors land in the quickfix list.
---@param dir string
---@param done? fun()  called only on success
function M.compile(dir, done)
	if compiling then
		return vim.notify("Already compiling", vim.log.levels.WARN)
	end
	compiling = true
	vim.cmd("silent! wall")
	vim.notify("Compiling " .. vim.fs.basename(dir) .. "…")

	vim.system({ "arduino-cli", "compile", "--no-color" }, { cwd = dir, text = true }, function(res)
		vim.schedule(function()
			compiling = false
			local output = (res.stdout or "") .. (res.stderr or "")
			local lines = vim.split(output, "\n", { trimempty = true })

			vim.fn.setqflist({}, "r", {
				title = "arduino-cli compile",
				lines = lines,
				efm = table.concat({
					"%f:%l:%c: %trror: %m",
					"%f:%l:%c: %tarning: %m",
					"%f:%l:%c: %tote: %m",
					"%f:%l: %trror: %m",
					"%-G%.%#",
				}, ","),
			})

			if res.code == 0 then
				-- e.g. "Sketch uses 924 bytes (2%) of program storage space."
				local size = output:match("Sketch uses[^\n]*") or "Compiled"
				vim.notify(size)
				if done then
					done()
				end
				return
			end

			if #vim.fn.getqflist() > 0 then
				vim.cmd("botright copen")
			else
				-- not a compiler error (missing core, bad fqbn, ...): show it all
				vim.notify(output, vim.log.levels.ERROR)
			end
		end)
	end)
end

---@param dir string
---@param baud? string
function M.monitor(dir, baud)
	baud = baud or tostring(vim.g.arduino_baud or 9600)
	local cmd = { "arduino-cli", "monitor", "--quiet", "--config", "baudrate=" .. baud }
	local port = M.sketch_config(dir).default_port
	if port then
		vim.list_extend(cmd, { "-p", port })
	end
	term_open("monitor", cmd, { cwd = dir, insert = true })
end

---@param dir string
function M.upload(dir)
	M.compile(dir, function()
		-- the monitor holds the port open, which makes the upload fail
		local reopen = term_alive("monitor")
		term_close("monitor")

		term_open("task", { "arduino-cli", "upload" }, {
			cwd = dir,
			on_exit = function(code)
				if code ~= 0 then
					vim.notify("Upload failed (see terminal)", vim.log.levels.ERROR)
					return
				end
				vim.notify("Uploaded")
				term_close("task")
				if reopen then
					M.monitor(dir)
				end
			end,
		})
	end)
end

---------------------------------------------------------------------------
-- Commands and keymaps
---------------------------------------------------------------------------

local command = vim.api.nvim_create_user_command

command("ArduinoAttach", function()
	M.attach(M.sketch_dir())
end, { desc = "Pick port and board for this sketch (writes sketch.yaml)" })

command("ArduinoCompile", function()
	with_board(M.compile)
end, { desc = "Compile the current Arduino sketch" })

command("ArduinoUpload", function()
	with_board(M.upload)
end, { desc = "Compile and upload the current Arduino sketch" })

command("ArduinoMonitor", function(args)
	if term_alive("monitor") then
		return term_close("monitor")
	end
	local baud = args.args ~= "" and args.args or nil
	with_board(function(dir)
		M.monitor(dir, baud)
	end)
end, {
	nargs = "?",
	desc = "Toggle the serial monitor (optional baud rate)",
	complete = function()
		return { "9600", "19200", "38400", "57600", "115200" }
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserArduino", { clear = true }),
	pattern = "arduino",
	callback = function(ev)
		local map = function(lhs, cmd, desc)
			vim.keymap.set("n", lhs, cmd, { buffer = ev.buf, desc = "Arduino: " .. desc })
		end
		map("<leader>aa", "<cmd>ArduinoAttach<cr>", "attach board")
		map("<leader>ac", "<cmd>ArduinoCompile<cr>", "compile")
		map("<leader>au", "<cmd>ArduinoUpload<cr>", "upload")
		map("<leader>am", "<cmd>ArduinoMonitor<cr>", "serial monitor")
	end,
})

return M
