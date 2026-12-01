-- lua/plugins/lsp.lua
--
-- Changes:
--   • Removed `denols` (Deno) — replaced by pure Node/npm JS/TS stack.
--   • Added `eslint` LSP (vscode-eslint-language-server, bundled with
--     vscode-langservers-extracted which is already installed).
--   • Added `jsconfig.json` to ts_ls root markers for pure-JS projects.
--   • Removed `~/.deno/bin/` from the executable fallback search.
--   • Added `~/.npm-global/bin/` for custom `npm config set prefix` setups.

return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "b0o/schemastore.nvim",
    },
    config = function()
      local cmp_nvim_lsp = require("cmp_nvim_lsp")
      local capabilities = cmp_nvim_lsp.default_capabilities()

      -- ============================================================
      -- 1. Register LspAttach FIRST — before anything that could fail
      -- ============================================================
      vim.api.nvim_create_autocmd("LspAttach", {
        desc = "LSP actions and keymaps",
        callback = function(args)
          local bufnr = args.buf
          local map = vim.keymap.set
          local opts = { buffer = bufnr, noremap = true, silent = true }

          -- Navigation
          map("n", "gD", vim.lsp.buf.declaration,
            vim.tbl_extend("force", opts, { desc = "Go to Declaration" }))
          map("n", "gd", vim.lsp.buf.definition,
            vim.tbl_extend("force", opts, { desc = "Go to Definition" }))
          map("n", "gi", vim.lsp.buf.implementation,
            vim.tbl_extend("force", opts, { desc = "Go to Implementation" }))
          map("n", "gR", vim.lsp.buf.references,
            vim.tbl_extend("force", opts, { desc = "Go to References" }))
          map("n", "<leader>D", vim.lsp.buf.type_definition,
            vim.tbl_extend("force", opts, { desc = "Go to Type Definition" }))

          -- Hover & Signature
          map("n", "K", vim.lsp.buf.hover,
            vim.tbl_extend("force", opts, { desc = "Hover Documentation" }))
          map("n", "<leader>k", vim.lsp.buf.signature_help,
            vim.tbl_extend("force", opts, { desc = "Signature Help" }))

          -- Refactoring
          map("n", "<leader>rn", vim.lsp.buf.rename,
            vim.tbl_extend("force", opts, { desc = "Rename Symbol" }))
          map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action,
            vim.tbl_extend("force", opts, { desc = "Code Action" }))

          -- Workspace
          map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder,
            vim.tbl_extend("force", opts, { desc = "Workspace: Add Folder" }))
          map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder,
            vim.tbl_extend("force", opts, { desc = "Workspace: Remove Folder" }))
          map("n", "<leader>wl", function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
          end, vim.tbl_extend("force", opts, { desc = "Workspace: List Folders" }))
        end,
      })

      -- ============================================================
      -- 2. Helper — find executables across common paths
      -- ============================================================
      local function get_cmd(executable, args, silent)
        local path = vim.fn.exepath(executable)
        if path == "" then
          local common_paths = {
            vim.fn.expand("~/.cargo/bin/" .. executable),
            vim.fn.expand("~/.local/bin/" .. executable),
            vim.fn.expand("~/.npm-global/bin/" .. executable), -- npm --prefix
            "/usr/local/bin/" .. executable,
            "/usr/bin/" .. executable,
          }
          for _, p in ipairs(common_paths) do
            if vim.fn.executable(p) == 1 then
              path = p
              break
            end
          end
          if path == "" then
            if not silent then
              vim.notify("Warning: " .. executable .. " not found in PATH", vim.log.levels.WARN)
            end
            return nil
          end
        end
        if args then
          return vim.list_extend({ path }, args)
        end
        return { path }
      end

      -- ============================================================
      -- 3. Global capabilities
      -- ============================================================
      vim.lsp.config("*", { capabilities = capabilities })

      -- ============================================================
      -- 4. Load schemastore defensively
      -- ============================================================
      local yaml_schemas = {}
      local ok_schema, schema_mod = pcall(require, "schemastore")
      if ok_schema and schema_mod and schema_mod.yaml then
        local ok_schemas, schemas = pcall(function()
          return schema_mod.yaml.schemas()
        end)
        if ok_schemas then
          yaml_schemas = schemas
        end
      end

      -- ============================================================
      -- 5. Server configurations
      -- ============================================================
      local servers = {
        lua_ls = {
          executable = "lua-language-server",
          opts = {
            filetypes = { "lua" },
            root_markers = {
              ".luarc.json", ".luarc.jsonc", ".luacheckrc",
              ".stylua.toml", "stylua.toml", "selene.toml", ".git",
            },
            settings = {
              Lua = {
                runtime = { version = "LuaJIT" },
                workspace = {
                  library = {
                    vim.fn.expand("$VIMRUNTIME/lua"),
                    vim.fn.stdpath("config") .. "/lua",
                  },
                  checkThirdParty = false,
                },
                diagnostics = { globals = { "vim", "require" } },
                telemetry = { enable = false },
                hint = { enable = true },
              },
            },
          },
        },
        basedpyright = {
          executable = "basedpyright-langserver",
          args = { "--stdio" },
          opts = {
            filetypes = { "python" },
            root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
            settings = {
              basedpyright = {
                analysis = {
                  typeCheckingMode = "basic",
                  autoSearchPaths = true,
                  useLibraryCodeForTypes = true,
                },
              },
            },
          },
        },
        rust_analyzer = {
          executable = "rust-analyzer",
          opts = {
            filetypes = { "rust" },
            root_markers = { "Cargo.toml", "Cargo.lock", "rust-project.json", ".git" },
            single_file_support = false,
            settings = {
              ["rust-analyzer"] = {
                check = { command = "clippy" },
                cargo = { allFeatures = true, loadOutDirsFromCheck = true },
                procMacro = { enable = true },
                diagnostics = { enable = true, experimental = { enable = false } },
                files = { excludeDirs = { "target", ".git", "node_modules" } },
              },
            },
          },
        },
        -- Node/npm JS/TS stack
        ts_ls = {
          executable = "typescript-language-server",
          args = { "--stdio" },
          opts = {
            filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
            root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
            single_file_support = false,
            init_options = { hostInfo = "neovim" },
          },
        },
        -- ESLint (bundled with vscode-langservers-extracted)
        eslint = {
          executable = "vscode-eslint-language-server",
          args = { "--stdio" },
          opts = {
            filetypes = {
              "javascript", "javascriptreact",
              "typescript", "typescriptreact",
              "vue", "svelte",
            },
            root_markers = {
              "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs", "eslint.config.ts",
              ".eslintrc", ".eslintrc.js", ".eslintrc.cjs",
              ".eslintrc.json", ".eslintrc.yaml", ".eslintrc.yml",
              "package.json",
            },
            single_file_support = false,
            settings = {
              -- Set useFlatConfig = true if your project uses eslint.config.js
              -- (ESLint 9+ flat config). Auto-detection is unreliable across
              -- versions, so it's explicit here. Flip the comment in your project
              -- by using :LspSettings, or override in a project-local .nvim.lua.
              useFlatConfig = false,
              -- Conform (prettierd) owns formatting; ESLint only lints.
              format = false,
              validate = "on",
              packageManager = "npm",
              workingDirectory = { mode = "auto" },
              codeAction = {
                disableRuleComment = { enable = true },
                showDocumentation = { enable = true },
              },
            },
          },
        },
        clangd = {
          executable = "clangd",
          opts = {
            filetypes = { "c", "cpp", "objc", "objcpp" },
            root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
            on_init = function(client, _)
              client.server_capabilities.offsetEncoding = { "utf-8" }
            end,
          },
        },
        bashls = {
          executable = "bash-language-server",
          args = { "start" },
          opts = { filetypes = { "sh", "bash" }, root_markers = { ".git" } },
        },
        marksman = {
          executable = "marksman",
          opts = {
            filetypes = { "markdown" },
            root_markers = { ".marksman.toml", ".git" },
            single_file_support = true,
          },
        },
        taplo = {
          executable = "taplo",
          args = { "lsp", "stdio" },
          opts = {
            filetypes = { "toml" },
            root_markers = { ".git" },
            on_init = function(client, _)
              client.server_capabilities.semanticTokensProvider = nil
            end,
            settings = { schema = { enabled = false, catalogs = {} } },
          },
        },
        yamlls = {
          executable = "yaml-language-server",
          args = { "--stdio" },
          opts = {
            filetypes = { "yaml" },
            root_markers = { ".git", ".yamllint", "yamlfmt.yaml" },
            single_file_support = true,
            settings = {
              yaml = {
                schemas = yaml_schemas,
                format = { enable = true, singleQuote = false, bracketSpacing = true },
                validate = true,
                hover = true,
                completion = true,
                customTags = {
                  "!reference sequence", "!include sequence", "!tag scalar",
                },
              },
              redhat = { telemetry = { enabled = false } },
            },
          },
        },
      }

      -- ============================================================
      -- 6. Configure + enable servers; collect missing executables
      -- ============================================================
      local configured_servers = {}
      local missing = {}
      for name, server in pairs(servers) do
        local cmd = get_cmd(server.executable, server.args, true)
        if cmd then
          server.opts.cmd = cmd
          vim.lsp.config(name, server.opts)
          table.insert(configured_servers, name)
        else
          table.insert(missing, server.executable)
        end
      end

      for _, name in ipairs(configured_servers) do
        vim.lsp.enable(name)
      end

      if #missing > 0 then
        vim.schedule(function()
          vim.notify(
            "LSP executables not found: " .. table.concat(missing, ", ")
              .. "\nRun :checkhealth vim.lsp for details.",
            vim.log.levels.WARN
          )
        end)
      end
    end,
  },
}