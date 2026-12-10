vim.pack.add({
	{ src = "https://github.com/stevearc/conform.nvim" },
})

-- In biome projects: sort imports, then format. Otherwise fall back to prettier.
local function biome_with_imports(bufnr)
	if require("conform").get_formatter_info("biome", bufnr).available then
		return { "biome-organize-imports", "biome" }
	end
	return { "prettier" }
end

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		-- Conform will run multiple formatters sequentially
		python = { "isort", "black" },
		-- You can customize some of the format options for the filetype (:help conform.format)
		rust = { "rustfmt", lsp_format = "fallback" },
		-- Conform will run the first available formatter
		javascript = biome_with_imports,
		typescript = biome_with_imports,
		javascriptreact = biome_with_imports,
		typescriptreact = biome_with_imports,
		json = { "biome", "prettier", stop_after_first = true },
		jsonc = { "biome", "prettier", stop_after_first = true },
		css = { "biome", "prettier", stop_after_first = true },
		html = { "prettier" },
	},
	formatters = {
		-- require_cwd = true - Only run this formatter if it's configured in the project root.
		-- For biome: only run if biome.json or biome.jsonc exists in project.
		-- This prevents formatting with the wrong tool. If your project doesn't use biome, it won't run. Only prettier will run.
		biome = { require_cwd = true },
		["biome-organize-imports"] = { require_cwd = true },
	},
	default_format_opts = {
		-- lsp_format = "fallback" - Try external formatters first. If none available, use LSP formatting.
		-- This gives you the best of both worlds. External formatters are usually better. But LSP formatting works as backup.
		lsp_format = "fallback",
	},
	format_on_save = function(bufnr)
		local ignore_filetypes = { "sql", "yaml", "yml" }
		if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
			return
		end

		if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
			return
		end

		local bufname = vim.api.nvim_buf_get_name(bufnr)
		if bufname:match("/node_modules/") then
			return
		end

		return { timeout_ms = 500, lsp_format = "fallback" }
	end,
})
