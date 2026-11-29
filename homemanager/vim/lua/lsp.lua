---------------
-- lsp config --
----------------
local capabilities = require("cmp_nvim_lsp").default_capabilities()

function noFloatingWins()
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		local width = vim.api.nvim_win_get_width(win)
		local height = vim.api.nvim_win_get_height(win)

		if width > 0 and height > 0 then
			return true
		end
	end
	return false
end

vim.o.updatetime = 320
vim.cmd([[ autocmd! CursorHold,CursorHoldI ]])

vim.diagnostic.config({
	underline = true,
	virtual_text = false,
	signs = false,
	update_in_insert = false,
	severity_sort = false,
})

vim.api.nvim_create_autocmd("LspAttach", {
	desc = "LSP keymaps and CursorHold diagnostics",
	callback = function(args)
		local bufnr = args.buf
		local bufopts = { noremap = true, silent = true, buffer = bufnr }
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
		vim.keymap.set("n", '"', vim.lsp.buf.hover, bufopts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, bufopts)
		vim.keymap.set("n", "<space>k", vim.lsp.buf.signature_help, bufopts)
		vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, bufopts)
		vim.keymap.set("n", "<space>D", vim.lsp.buf.type_definition, bufopts)
		vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, bufopts)
		vim.keymap.set("n", "<space>ca", vim.lsp.buf.code_action, bufopts)
		vim.keymap.set("n", "<space>h", vim.lsp.buf.references, bufopts)
		-- `vim.lsp.buf.formatting` was removed in Neovim 0.12; `format()` replaces it.
		vim.keymap.set("n", "<space>f", function()
			vim.lsp.buf.format()
		end, bufopts)
		vim.api.nvim_create_autocmd("CursorHold", {
			buffer = bufnr,
			callback = function()
				local opts = {
					focusable = false,
					close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
					border = "rounded",
					source = "always",
					prefix = " ",
					scope = "cursor",
				}
				if noFloatingWins() then
					vim.diagnostic.open_float(nil, opts)
				end
			end,
		})
	end,
})

vim.lsp.config("*", {
	capabilities = capabilities,
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
			},
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				-- Make the server aware of Neovim runtime files
				library = vim.api.nvim_get_runtime_file("", true),
			},
			telemetry = {
				enable = false,
			},
		},
	},
})

vim.lsp.enable({
	"pyright",
	"ts_ls",
	"rust_analyzer",
	"lua_ls",
	"cssls",
	"bashls",
	"jsonls",
	"nil_ls",
})

----------------------
-- float colors --
-----------------------

vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#6e7c8c", fg = "#081019" })
vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#289173" })
