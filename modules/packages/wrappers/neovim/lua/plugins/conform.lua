require("conform").setup({
	default_format_opts = {
		lsp_format = "fallback", -- use LSP format if no formatter is configured
	},
	formatters_by_ft = {
		lua = { "stylua" },
		rust = { "rustfmt" },
		nix = { "nixfmt" },
		javascript = { "prettierd", "prettier", stop_after_first = true },
		typescript = { "prettierd", "prettier", stop_after_first = true },
		html = { "prettierd", "prettier", stop_after_first = true },
		css = { "prettierd", "prettier", stop_after_first = true },
		typst = { "typstyle" },
	},
})

-- Format with conform (prefer this over raw vim.lsp.buf.format)
vim.keymap.set({ "n", "v" }, "<leader>F", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

-- Turn format on save off/on, everywhere or for one buffer
vim.keymap.set("n", "<leader>tf", function()
	vim.g.disable_autoformat = not vim.g.disable_autoformat
	vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
end, { desc = "Toggle format on save" })

vim.keymap.set("n", "<leader>tF", function()
	vim.b.disable_autoformat = not vim.b.disable_autoformat
	vim.notify("Format on save (this buffer): " .. (vim.b.disable_autoformat and "off" or "on"))
end, { desc = "Toggle format on save (buffer)" })
