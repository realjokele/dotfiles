vim.pack.add({
	{
		src = "https://github.com/saghen/blink.cmp",
		version = vim.version.range("^1"),
	},
})

-- Lazy load on first insert mode entry (may not necessary)
local group = vim.api.nvim_create_augroup("BlinkCmpLazyLoad", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
	pattern = "*",
	group = group,
	once = true,

	callback = function()
		require("blink.cmp").setup({
			keymap = { preset = "enter" },

			appearance = {
				nerd_font_variant = "mono",
				use_nvim_cmp_as_default = true,
			},

			completion = {
				-- This enables/disables auto-showing documentation popup.
				-- You can show/hide it manually with Ctrl+Space.
				documentation = { auto_show = true },
			},

			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				providers = {
					lsp = {
						-- Rank CSS values/properties with broad browser support
						-- ("Widely available" Baseline note from cssls) above obscure ones
						transform_items = function(_, items)
							for _, item in ipairs(items) do
								if item.client_name == "cssls" then
									local doc = item.documentation
									local text = type(doc) == "table" and doc.value or doc
									if type(text) == "string" and text:find("Widely available", 1, true) then
										item.score_offset = (item.score_offset or 0) + 10
									end
								end
							end
							return items
						end,
					},
				},
			},

			fuzzy = { implementation = "prefer_rust_with_warning" },
		})
	end,
})
