-- Catppuccin Mocha, the same theme Zed uses. It ships highlight groups for
-- treesitter captures and LSP semantic tokens, which the built-in default
-- colorscheme mostly leaves plain.
require("catppuccin").setup({
	flavour = "mocha",
	-- kitty draws its own translucent background (background_opacity)
	transparent_background = true,
	float = { transparent = false, solid = false },
	term_colors = true,
	styles = {
		comments = { "italic" },
		conditionals = {},
		keywords = { "italic" },
	},
	lsp_styles = {
		underlines = {
			errors = { "undercurl" },
			warnings = { "undercurl" },
			hints = { "underline" },
			information = { "underline" },
		},
	},
	-- treesitter, semantic tokens and LSP groups are built in
	integrations = {
		telescope = { enabled = true },
		fidget = true,
		harpoon = true,
		mini = { enabled = true, indentscope_color = "overlay0" },
	},
})

vim.cmd.colorscheme("catppuccin")
