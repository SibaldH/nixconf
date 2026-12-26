-- AI: Copilot suggests code inline, Claude Code is the chat for bigger tasks.
-- First use: run :LspCopilotSignIn, and sign in to Claude Code with <leader>ic.

local map = vim.keymap.set

---------------------------------------------------------------------------
-- Copilot (inline suggestions, shown by Neovim itself)
---------------------------------------------------------------------------

-- Files whose contents should never be sent to Copilot
local private_patterns = {
	"^%.env",
	"%.env$",
	"%.pem$",
	"%.key$",
	"%.age$",
	"%.gpg$",
	"%.kdbx$",
	"^id_",
	"^%.netrc$",
	"^%.pgpass$",
	"credential",
	"password",
	"secret",
}

local function is_private(path)
	local name = vim.fs.basename(path):lower()
	for _, pattern in ipairs(private_patterns) do
		if name:find(pattern) then
			return true
		end
	end
	return false
end

vim.lsp.config("copilot", {
	-- Copilot only attaches when on_dir is called
	root_dir = function(bufnr, on_dir)
		local path = vim.api.nvim_buf_get_name(bufnr)
		local is_file = path ~= "" and vim.bo[bufnr].buftype == "" and not path:find("^%a+://") -- e.g. oil://
		if not is_file or is_private(path) then
			return
		end
		on_dir(vim.fs.root(bufnr, ".git") or vim.fs.dirname(path))
	end,
})
vim.lsp.enable("copilot")
vim.lsp.inline_completion.enable(true)

map("i", "<C-l>", function()
	vim.lsp.inline_completion.get()
end, { desc = "Copilot: accept suggestion" })
map("i", "<M-n>", function()
	vim.lsp.inline_completion.select({ count = 1 })
end, { desc = "Copilot: next suggestion" })
map("i", "<M-p>", function()
	vim.lsp.inline_completion.select({ count = -1 })
end, { desc = "Copilot: previous suggestion" })

map("n", "<leader>ti", function()
	local enable = not vim.lsp.inline_completion.is_enabled()
	vim.lsp.inline_completion.enable(enable)
	vim.notify("Copilot suggestions: " .. (enable and "on" or "off"))
end, { desc = "Toggle Copilot suggestions" })

---------------------------------------------------------------------------
-- Claude Code (chat in a split)
---------------------------------------------------------------------------
require("claudecode").setup({
	terminal = { provider = "native" },
})

-- Also works from inside the chat, where normal-mode keys don't
map({ "n", "t" }, "<C-,>", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude: jump to or hide chat" })

map("n", "<leader>ic", "<cmd>ClaudeCode<cr>", { desc = "Claude: toggle chat" })
map("n", "<leader>ir", "<cmd>ClaudeCode --resume<cr>", { desc = "Claude: resume a chat" })
map("n", "<leader>ib", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Claude: add this file" })
map("x", "<leader>is", "<cmd>ClaudeCodeSend<cr>", { desc = "Claude: send selection" })
map("n", "<leader>ia", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Claude: accept edit" })
map("n", "<leader>id", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Claude: reject edit" })
