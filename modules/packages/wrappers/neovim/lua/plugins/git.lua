-- Git without leaving nvim.
--   Neogit   : status screen (stage, commit, push, pull, rebase, stash, log). Press ? in it for all keys.
--   Diffview : side-by-side diffs and file history.
--   mini.diff: hunk signs in the gutter; gh / gH on a hunk to stage / reset it, [h ]h to jump.
--   mini.git : :Git <anything> runs git and shows the output in a buffer.

local map = vim.keymap.set

require("mini.git").setup()

require("mini.diff").setup({
	-- Defaults, written out so they are easy to find:
	--   gh{motion} / ghh / visual gh  stage the hunk(s)
	--   gH{motion} / gHH / visual gH  reset the hunk(s) to the index
	--   [h ]h  previous / next hunk,  [H ]H  first / last hunk
	mappings = {
		apply = "gh",
		reset = "gH",
		textobject = "gh",
		goto_first = "[H",
		goto_prev = "[h",
		goto_next = "]h",
		goto_last = "]H",
	},
})

require("diffview").setup({
	enhanced_diff_hl = true,
})

local neogit = require("neogit")
-- Neogit opens as a centered float like the terminal (lua/plugins/terminal.lua);
-- q closes it. Diffview can only open a tab: <leader>gq closes it.
local float = { kind = "floating" }
neogit.setup({
	kind = "floating",
	floating = {
		relative = "editor",
		width = 0.8,
		height = 0.8,
		style = "minimal",
		border = "rounded",
	},
	-- Every view below defaults to a tab
	commit_editor = float,
	commit_select_view = float,
	log_view = float,
	reflog_view = float,
	stash = float,
	refs_view = float,
	integrations = {
		diffview = true, -- `d` in Neogit opens the diff in Diffview
		telescope = true,
	},
})

-- Status / actions
map("n", "<leader>gg", function()
	neogit.open()
end, { desc = "Git status (Neogit)" })
map("n", "<leader>gc", function()
	neogit.open({ "commit" })
end, { desc = "Git commit" })
map("n", "<leader>gp", function()
	neogit.open({ "push" })
end, { desc = "Git push" })
map("n", "<leader>gP", function()
	neogit.open({ "pull" })
end, { desc = "Git pull" })
map("n", "<leader>gl", function()
	neogit.open({ "log" })
end, { desc = "Git log" })

-- Diffs / history
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Git diff (working tree)" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git history (this file)" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Git history (repo)" })
map("x", "<leader>gh", ":DiffviewFileHistory<cr>", { desc = "Git history (selected lines)" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" })

-- Hunks / blame
map("n", "<leader>go", function()
	MiniDiff.toggle_overlay()
end, { desc = "Toggle inline diff overlay" })
map({ "n", "x" }, "<leader>gb", function()
	MiniGit.show_at_cursor()
end, { desc = "Git blame / info at cursor" })
map("n", "<leader>gB", "<cmd>vertical Git blame -- %<cr>", { desc = "Git blame (file)" })

-- Pickers
local builtin = require("telescope.builtin")
map("n", "<leader>gs", builtin.git_status, { desc = "Git changed files (picker)" })
map("n", "<leader>gS", builtin.git_branches, { desc = "Git branches (picker)" })
