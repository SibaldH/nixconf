-- Keymaps when a client attaches
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
	callback = function(ev)
		-- Copilot attaches to nearly every file but only offers suggestions
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client.name == "copilot" then
			return
		end

		local bufnr = ev.buf
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
		end

		map("n", "gd", vim.lsp.buf.definition, "LSP definition")
		map("n", "gD", vim.lsp.buf.declaration, "LSP declaration")
		map("n", "gr", vim.lsp.buf.references, "LSP references")
		map("n", "gi", vim.lsp.buf.implementation, "LSP implementation")
		map("n", "K", vim.lsp.buf.hover, "LSP hover")
		map("n", "<leader>rn", vim.lsp.buf.rename, "LSP rename")
		map("n", "<leader>ca", vim.lsp.buf.code_action, "LSP code action")
	end,
})

-- Optional defaults for every server
vim.lsp.config("*", {
	capabilities = require("mini.completion").get_lsp_capabilities(),
})

-- Per-server settings (configs still come from nvim-lspconfig's lsp/ dir)
vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = { command = "clippy" },
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			workspace = { checkThirdParty = false },
			telemetry = { enable = false },
		},
	},
})

vim.lsp.config("tinymist", {
	settings = {
		formatterMode = "typstyle",
		exportPdf = "onSave", -- keep a PDF next to the .typ file as you save
	},
})

-- The board comes from the sketch's sketch.yaml (see plugins/arduino.lua);
-- without it the server would assume an Uno and flag ESP32 code as errors.
vim.lsp.config("arduino_language_server", {
	cmd = function(dispatchers, config)
		local arduino = require("plugins.arduino")
		local cmd = { "arduino-language-server", "-cli", "arduino-cli", "-clangd", "clangd" }
		local fqbn = arduino.fqbn(config.root_dir)
		if fqbn then
			vim.list_extend(cmd, { "-fqbn", fqbn })
		end
		local cli_config = vim.fn.expand("~/.arduino15/arduino-cli.yaml")
		if vim.uv.fs_stat(cli_config) then
			vim.list_extend(cmd, { "-cli-config", cli_config })
		end
		return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir })
	end,
	filetypes = { "arduino" },
	-- the sketch folder, never a surrounding git repo
	root_dir = function(bufnr, on_dir)
		on_dir(require("plugins.arduino").sketch_dir(bufnr))
	end,
})

-- Enable: activates for the server's filetypes
for _, name in ipairs({
	"rust_analyzer",
	"nixd",
	"lua_ls",
	"html",
	"cssls",
	"jsonls",
	"ts_ls",
	"tinymist",
	"clangd",
	"arduino_language_server",
}) do
	vim.lsp.enable(name)
end
