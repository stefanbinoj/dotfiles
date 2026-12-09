return {
	{
		"hrsh7th/cmp-nvim-lsp",
	},

	{
		"github/copilot.vim",
		config = function()
			-- Copilot ghost-text keymaps (insert mode)
			--   <Tab>   accept the whole suggestion (plugin default)
			--   <C-l>   accept the next word
			--   <C-k>   accept the next line
			--   <M-]>   next suggestion / <alt-[> previous suggestion (plugin default)
			--   <C-]>   dismiss suggestion (plugin default)
			vim.keymap.set("i", "<C-l>", "<Plug>(copilot-accept-word)", { desc = "Copilot: accept word" })
			vim.keymap.set("i", "<C-k>", "<Plug>(copilot-accept-line)", { desc = "Copilot: accept line" })
		end,
	},
	{
		-- Snippet engine: needed to expand LSP completions like `foo(${1:a}, ${2:b})`
		"L3MON4D3/LuaSnip",
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-buffer", -- 👈 suggests words from current buffer
			"hrsh7th/cmp-path", -- 👈 suggests file paths
		},
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},
				window = {
					completion = cmp.config.window.bordered(),
					documentation = cmp.config.window.bordered(),
				},
				-- Completion menu keymaps (insert mode)
				--   <C-space>     open the menu manually
				--   <C-n> / <C-p> next / previous item (also opens the menu if closed)
				--   <Down>/<Up>   next / previous item without inserting it
				--   <C-y>         confirm (picks the first item if none is selected)
				--   <C-e>         close the menu
				mapping = cmp.mapping.preset.insert({
					["<C-space>"] = cmp.mapping.complete(),
					["<C-y>"] = cmp.mapping.confirm({ select = true }),
				}),
				-- Order = priority in the menu
				sources = {
					{ name = "nvim_lsp" }, -- language server: variables, functions, fields, imports, auto-imports
					{ name = "path" }, -- file paths after ./ ../ or /
					{ name = "buffer" }, -- words in the current file (fallback for comments, strings, no-LSP files)
				},
			})
		end,
	},
}
