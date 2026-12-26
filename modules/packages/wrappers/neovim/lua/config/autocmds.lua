vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking text",
	group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- Don't auto-continue comments on newline
vim.api.nvim_create_autocmd("FileType", {
	desc = "No automatic comment continuation",
	group = vim.api.nvim_create_augroup("NoAutoComment", { clear = true }),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- Treat kebab-case as one word only where it is part of the language
vim.api.nvim_create_autocmd("FileType", {
	desc = "Dash is a word character in CSS and HTML",
	group = vim.api.nvim_create_augroup("KebabKeyword", { clear = true }),
	pattern = { "css", "scss", "less", "html" },
	callback = function()
		vim.opt_local.iskeyword:append("-")
	end,
})

-- Format on save (toggle with <leader>tf / <leader>tF, see plugins/conform.lua)
vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("ConformFormat", { clear = true }),
	callback = function(ev)
		if vim.g.disable_autoformat or vim.b[ev.buf].disable_autoformat then
			return
		end
		require("conform").format({
			bufnr = ev.buf,
			async = false,
			lsp_format = "fallback",
		})
	end,
})
