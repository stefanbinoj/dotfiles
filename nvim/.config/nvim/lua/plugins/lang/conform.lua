return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	init = function()
		vim.opt.textwidth = 140 -- Default line width before wrapping.
		vim.opt.tabstop = 4 -- How wide a tab character looks.
		vim.opt.softtabstop = 4 -- How many columns Tab/Backspace uses while editing.
		vim.opt.shiftwidth = 4 -- Indentation size for >>, <<, and auto-indent.
		vim.opt.expandtab = false -- Insert tab characters instead of spaces.
		vim.g.editorconfig = true -- Let project .editorconfig settings override these defaults.
	end,
	keys = {
		{
			"<leader>gf",
			function()
				require("conform").format({ async = true, lsp_format = "never" })
			end,
			desc = "Format buffer",
		},
	},
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			c = { "clang_format" },
			javascript = { "prettierd" },
			javascriptreact = { "prettierd" },
			typescript = { "prettierd" },
			typescriptreact = { "prettierd" },
			json = { "prettierd" },
			jsonc = { "prettierd" },
			yaml = { "prettierd" },
			markdown = { "prettierd" },
			html = { "prettierd" },
			ruby = { "rubocop" },
		},
		-- format_on_save = {
		-- 	timeout_ms = 500,
		-- 	lsp_format = "never",
		-- },
	},
}
