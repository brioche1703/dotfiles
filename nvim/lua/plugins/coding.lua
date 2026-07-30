return {
	{
		"zadirion/Unreal.nvim",
		dependencies = {
			"tpope/vim-dispatch",
		},
		ft = { "cpp", "c", "h", "hpp", "cs", "json" },
		cmd = {
			"UnrealBuild",
			"UnrealRun",
			"UnrealGen",
			"UnrealGenWithEngine",
			"UnrealCD",
		},
		config = function()
			local commands = require("unreal.commands")
			if not commands._absolute_project_path_patch then
				local find_file_with_extension = commands._find_file_with_extension
				commands._find_file_with_extension = function(filepath, extension)
					local project_dir, project_path = find_file_with_extension(filepath, extension)
					if not project_dir then
						return nil
					end

					project_dir = vim.fn.fnamemodify(project_dir, ":p:h")
					project_path = vim.fn.fnamemodify(project_path, ":p")
					return project_dir, project_path
				end
				commands._absolute_project_path_patch = true
			end

			if commands._nested_rsp_patch then
				return
			end

			local function file_exists(path)
				local stat = vim.uv.fs_stat(path)
				return stat and stat.type == "file"
			end

			local function rsp_dir(path)
				return path:match("^(.*)[/\\][^/\\]*$") or "."
			end

			local function normalize_rsp_reference(path, base_dir)
				path = path:gsub("\\\\", "/"):gsub("\\", "/")
				if path:match("^%a:/") then
					return path
				end
				return base_dir .. "/" .. path
			end

			local function collect_rsp_lines(path, collected, seen)
				path = path:gsub("\\\\", "/"):gsub("\\", "/")
				if seen[path] then
					return
				end
				seen[path] = true

				local base_dir = rsp_dir(path)
				for line in io.lines(path) do
					local nested = line:match('^%s*@"([^"]+)"%s*$')
					if nested then
						local nested_path = normalize_rsp_reference(nested, base_dir)
						if file_exists(nested_path) then
							collect_rsp_lines(nested_path, collected, seen)
						end
					else
						table.insert(collected, line)
					end
				end
			end

			local function project_dir_from_rsp(rsppath)
				return rsppath:gsub("\\", "/"):match("^(.-)/Intermediate/")
			end

			local function engine_dir_from_rsp(rsppath)
				local project_dir = project_dir_from_rsp(rsppath)
				if not project_dir then
					return nil
				end

				local config_path = project_dir .. "/UnrealNvim.json"
				if not file_exists(config_path) then
					return nil
				end

				local ok, config = pcall(vim.json.decode, table.concat(vim.fn.readfile(config_path), "\n"))
				if not ok or not config or not config.EngineDir then
					return nil
				end

				return config.EngineDir:gsub("\\\\", "/"):gsub("\\", "/"):gsub("/$", "")
			end

			_G.ExtractRSP = function(rsppath)
				local extra_flags = "-std=c++20 -Wno-deprecated-enum-enum-conversion -Wno-deprecated-anon-enum-enum-conversion -ferror-limit=0 -Wno-inconsistent-missing-override"
				local engine_dir = engine_dir_from_rsp(rsppath)
				local extra_includes = {}
				if engine_dir then
					extra_includes = {
						engine_dir .. "/Engine/Source/Runtime/CoreUObject/Public/UObject/ObjectMacros.h",
						engine_dir .. "/Engine/Source/Runtime/Core/Public/Misc/EnumRange.h",
					}
				end

				rsppath = rsppath:gsub("\\\\", "/"):gsub("\\", "/")
				if not file_exists(rsppath) then
					return
				end

				local rsp_lines = {}
				collect_rsp_lines(rsppath, rsp_lines, {})

				local lines = {}
				local is_first_line = true
				for _, line in ipairs(rsp_lines) do
					local keep = false
					if is_first_line then
						keep = true
					end
					if line:find("^/FI") then
						keep = true
					end
					if line:find("^/I") then
						keep = true
					end
					if line:find("^/D") then
						keep = true
					end
					if line:find("^-W") then
						keep = true
					end

					line = line:gsub("^/FI", "-include ")
					line = line:gsub("^(/I )(.*)", '-I "%2"')
					line = line:gsub("^/D", "-D")

					if keep then
						table.insert(lines, line)
					end
					is_first_line = false
				end

				for _, include in ipairs(extra_includes) do
					table.insert(lines, '-include "' .. include .. '"')
				end
				table.insert(lines, extra_flags)

				return table.concat(lines, "\n")
			end
			commands._nested_rsp_patch = true
		end,
	},

	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
		},
		opts = function(_, opts)
			local cmp = require("cmp")
			local luasnip = require("luasnip")

			opts.snippet = {
				expand = function(args)
					luasnip.lsp_expand(args.body)
				end,
			}
			opts.mapping = vim.tbl_extend("force", opts.mapping or {}, {
				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.confirm({ select = true })
					elseif luasnip.expand_or_jumpable() then
						luasnip.expand_or_jump()
					else
						fallback()
					end
				end, { "i", "s" }),
				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					elseif luasnip.jumpable(-1) then
						luasnip.jump(-1)
					else
						fallback()
					end
				end, { "i", "s" }),
			})
			opts.sources = cmp.config.sources(vim.list_extend(opts.sources or {}, {
				{ name = "luasnip" },
			}))
			opts.window = {
				completion = cmp.config.window.bordered(),
				documentation = cmp.config.window.bordered(),
			}
		end,
	},

	{
		"L3MON4D3/LuaSnip",
		dependencies = {
			"rafamadriz/friendly-snippets",
		},
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load()
			require("luasnip.loaders.from_vscode").lazy_load({
				paths = { vim.fn.stdpath("config") .. "/snippets" },
			})
		end,
	},

	{
		"neovim/nvim-lspconfig",
		opts = function(_, opts)
			opts.servers = opts.servers or {}

			opts.servers.basedpyright = vim.tbl_deep_extend("force", opts.servers.basedpyright or {}, {
				enabled = true,
			})
			opts.servers.pyright = vim.tbl_deep_extend("force", opts.servers.pyright or {}, {
				enabled = false,
			})
			opts.servers.clangd = vim.tbl_deep_extend("force", opts.servers.clangd or {}, {
				cmd = {
					"C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/Llvm/x64/bin/clangd.exe",
					"--background-index",
					"--clang-tidy",
					"--completion-style=detailed",
				},
			})
			opts.servers.cmake = vim.tbl_deep_extend("force", opts.servers.cmake or {}, {
				enabled = true,
			})
			opts.servers.lua_ls = vim.tbl_deep_extend("force", opts.servers.lua_ls or {}, {
				enabled = true,
				settings = {
					Lua = {
						diagnostics = {
							globals = {
								"vim",
							},
						},
						workspace = {
							checkThirdParty = false,
						},
					},
				},
			})

			return opts
		end,
	},

	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			ensure_installed = {
				"clangd",
				"basedpyright",
				"lua_ls",
				"cmake",
			},
		},
	},

	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = {
			"mason-org/mason.nvim",
		},
		opts = {
			ensure_installed = {
				"clang-format",
				"stylua",
				"ruff",
			},
		},
	},

	{
		"stevearc/conform.nvim",
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({
						async = true,
						lsp_format = "fallback",
					})
				end,
				mode = { "n", "v" },
				desc = "Format file",
			},
		},
		opts = {
			formatters_by_ft = {
				c = { "clang_format" },
				cpp = { "clang_format" },
				python = { "ruff_format" },
				lua = { "stylua" },
			},
		},
	},

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		lazy = false,
		opts = {
			ensure_installed = {
				"bash",
				"c",
				"cmake",
				"cpp",
				"json",
				"lua",
				"markdown",
				"markdown_inline",
				"python",
				"vim",
				"vimdoc",
				"yaml",
			},
		},
		config = function()
			vim.api.nvim_create_autocmd("FileType", {
				callback = function()
					pcall(vim.treesitter.start)
				end,
			})
		end,
	},
	{
		"igorlfs/nvim-dap-view",
		dependencies = {
			"mfussenegger/nvim-dap",
		},
		opts = {
			auto_toggle = true,
			follow_tab = true,
			switchbuf = "usevisible,usetab,newtab",
		},
		config = function(_, opts)
			require("dap-view").setup(opts)

			local dap_view = require("dap-view")
			vim.keymap.set("n", "<leader>du", dap_view.toggle, { desc = "Toggle DAP view" })
			vim.keymap.set("n", "<leader>dw", "<cmd>DapViewWatch<CR>", { desc = "DAP watch word" })
			vim.keymap.set("v", "<leader>dw", "<cmd>DapViewWatch<CR>", { desc = "DAP watch selection" })
			vim.keymap.set("n", "<leader>dh", dap_view.hover, { desc = "DAP hover" })

			local dap = require("dap")
			dap.defaults.fallback.switchbuf = "usevisible,usetab,newtab"
		end,
	},
	{
		"theHamsta/nvim-dap-virtual-text",
		dependencies = {
			"mfussenegger/nvim-dap",
			"nvim-treesitter/nvim-treesitter",
		},
		opts = {
			enabled = true,
			enabled_commands = true,
			highlight_changed_variables = true,
			only_first_definition = true,
			all_references = false,
			clear_on_continue = false,
			commented = true,
		},
		config = function(_, opts)
			require("nvim-dap-virtual-text").setup(opts)
			vim.keymap.set("n", "<leader>dv", "<cmd>DapVirtualTextToggle<CR>", { desc = "Toggle DAP virtual text" })
		end,
	},
	{
		"mfussenegger/nvim-dap",
		opts = function()
			local dap = require("dap")

			dap.adapters.codelldb = {
				type = "executable",
				command = vim.fn.stdpath("data")
					.. "/mason/packages/codelldb/extension/adapter/codelldb.exe",
			}

			local function unreal_editor_program()
				local debug_game = "C:/Epic/UE_5.8/Engine/Binaries/Win64/UnrealEditor-Win64-DebugGame.exe"
				if vim.fn.filereadable(debug_game) == 1 then
					return debug_game
				end
				return "C:/Epic/UE_5.8/Engine/Binaries/Win64/UnrealEditor.exe"
			end

			local function pick_unreal_process()
				return require("dap.utils").pick_process({
					prompt = "Select UnrealEditor process:",
					filter = function(proc)
						return proc.name:lower():find("unrealeditor", 1, true) ~= nil
					end,
				})
			end

			local unreal_attach = {
				name = "Attach to UnrealEditor (CodeLLDB)",
				type = "codelldb",
				request = "attach",
				pid = pick_unreal_process,
				cwd = vim.fn.getcwd(),
			}

			dap.configurations.cpp = dap.configurations.cpp or {}
			table.insert(dap.configurations.cpp, unreal_attach)

			dap.configurations.c = dap.configurations.cpp
		end,
	},
}
