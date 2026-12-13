vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
})

vim.lsp.enable({
	"lua_ls",
	"ts_ls",
	"tailwindcss",
	"cssls",
	-- Completion / go-to-definition for CSS custom properties (design tokens)
	"css_variables",
	-- Only attaches in projects with a biome.json(c) (see nvim-lspconfig lsp/biome.lua)
	"biome",
})

-- typescript-plugin-css-modules: typed class names from `import styles from "./x.module.css"`.
-- Installed into a private prefix (not tied to the nvm node version or Mason's package dir).
-- Install/update manually: npm install --prefix ~/.local/share/nvim/ts-plugins typescript-plugin-css-modules
local ts_plugins_dir = vim.fn.stdpath("data") .. "/ts-plugins"
local css_modules_plugin = ts_plugins_dir .. "/node_modules/typescript-plugin-css-modules"
if not vim.uv.fs_stat(css_modules_plugin) and vim.fn.executable("npm") == 1 then
	vim.notify("Installing typescript-plugin-css-modules…")
	vim.system(
		{ "npm", "install", "--prefix", ts_plugins_dir, "--no-fund", "--no-audit", "typescript-plugin-css-modules" },
		{},
		vim.schedule_wrap(function(res)
			if res.code == 0 then
				vim.notify("typescript-plugin-css-modules installed; restart ts_ls with :lsp restart ts_ls")
			else
				vim.notify("typescript-plugin-css-modules install failed:\n" .. res.stderr, vim.log.levels.ERROR)
			end
		end)
	)
end

vim.lsp.config("ts_ls", {
	init_options = {
		hostInfo = "neovim",
		plugins = {
			{ name = "typescript-plugin-css-modules", location = ts_plugins_dir .. "/node_modules" },
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				-- Avoid warning
				globals = { "vim" },
			},
		},
	},
})

local function augroup(name)
	return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

local default_keymaps = {
	{ keys = "<leader>ca", func = vim.lsp.buf.code_action, desc = "Code Actions" },
	{ keys = "<leader>cr", func = vim.lsp.buf.rename, desc = "Code Rename" },
	{ keys = "<leader>k", func = vim.lsp.buf.hover, desc = "Hover Documentation", has = "hoverProvider" },
	{ keys = "K", func = vim.lsp.buf.hover, desc = "Hover (alt)", has = "hoverProvider" },
	{ keys = "gd", func = vim.lsp.buf.definition, desc = "Goto Definition", has = "definitionProvider" },
}

-- I use blink.cmp for completion, but you can use native completion too
local completion = vim.g.completion_mode or "blink" -- or 'native' for built-in completion
vim.api.nvim_create_autocmd("LspAttach", {
	group = augroup("lsp_attach"),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		local buf = args.buf
		if client then
			-- Built-in completion
			if completion == "native" and client:supports_method("textDocument/completion") then
				vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
			end

			-- Inlay hints
			-- if client:supports_method("textDocument/inlayHints") then
			-- 	vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
			-- end

			if client:supports_method("textDocument/documentColor") then
				vim.lsp.document_color.enable(true, { bufnr = args.buf }, {
					style = "background", -- 'background', 'foreground', or 'virtual'
				})
			end

			for _, km in ipairs(default_keymaps) do
				-- Only bind if there's no `has` requirement, or the server supports it
				if not km.has or client.server_capabilities[km.has] then
					vim.keymap.set(
						km.mode or "n",
						km.keys,
						km.func,
						{ buffer = buf, desc = "LSP: " .. km.desc, nowait = km.nowait }
					)
				end
			end
		end
	end,
})
