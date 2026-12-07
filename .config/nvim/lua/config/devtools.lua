-- VS Code-like setup for Python and JavaScript/TypeScript

-- Tools that are not LSP servers
local util = require("config.util")
util.setup("mason-tool-installer", {
    ensure_installed = util.online() and { "prettier", "stylua" } or {},
})

-- Every server gets blink.cmp's capabilities (snippets, resolve, etc.)
vim.lsp.config("*", {
    capabilities = (function()
        local ok, blink = pcall(require, "blink.cmp")
        return ok and blink.get_lsp_capabilities() or nil
    end)(),
})

-- Python: basedpyright for types/completion, ruff for lint/format/imports
vim.lsp.config("basedpyright", {
    settings = {
        basedpyright = {
            disableOrganizeImports = true, -- ruff does it
            analysis = {
                typeCheckingMode = "standard",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                autoImportCompletions = true,
                diagnosticMode = "openFilesOnly",
            },
        },
    },
})
-- let basedpyright own hover
vim.lsp.config("ruff", {
    on_attach = function(client) client.server_capabilities.hoverProvider = false end,
})

-- JS/TS/Vue: inlay hints, auto-imports, and Vue TypeScript plugin via vtsls
local ts_hints = {
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    variableTypes = { enabled = false },
    functionLikeReturnTypes = { enabled = true },
}
local vue_language_server_path = vim.fn.stdpath("data")
    .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
vim.lsp.config("vtsls", {
    filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
    settings = {
        vtsls = {
            autoUseWorkspaceTsdk = true,
            tsserver = {
                globalPlugins = {
                    {
                        name = "@vue/typescript-plugin",
                        location = vue_language_server_path,
                        languages = { "vue" },
                        configNamespace = "typescript",
                        enableForWorkspaceTypeScriptVersions = true,
                    },
                },
            },
        },
        typescript = { inlayHints = ts_hints, updateImportsOnFileMove = { enabled = "always" } },
        javascript = { inlayHints = ts_hints, updateImportsOnFileMove = { enabled = "always" } },
    },
})
vim.lsp.config("eslint", {
    settings = { workingDirectories = { mode = "auto" } },
})

-- Other languages: server settings
vim.lsp.config("gopls", {
    settings = { gopls = {
        gofumpt = true,
        staticcheck = true,
        usePlaceholders = true,
        analyses = { unusedparams = true, shadow = true, unusedwrite = true },
        hints = { parameterNames = true, assignVariableTypes = true, compositeLiteralFields = true,
            constantValues = true, rangeVariableTypes = true },
    } },
})
vim.lsp.config("rust_analyzer", {
    settings = { ["rust-analyzer"] = {
        check = { command = "clippy" },
        cargo = { allFeatures = true },
        procMacro = { enable = true },
        inlayHints = { closingBraceHints = { minLines = 20 } },
    } },
})
vim.lsp.config("clangd", {
    cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu",
        "--completion-style=detailed", "--function-arg-placeholders", "--fallback-style=llvm" },
    capabilities = { offsetEncoding = { "utf-16" } },
})
vim.lsp.config("tinymist", {
    settings = { formatterMode = "typstyle", exportPdf = "onType", semanticTokens = "disable" },
})
vim.lsp.config("lua_ls", {
    on_init = function(client)
        local root = client.workspace_folders and client.workspace_folders[1]
            and client.workspace_folders[1].name
        if root and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc")) then
            return
        end
        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
            runtime = { version = "LuaJIT" },
            workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
        })
        client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    end,
    settings = { Lua = {
        telemetry = { enable = false },
        hint = { enable = true },
        completion = { callSnippet = "Replace" },
    } },
})

-- Manual formatting with F3 (Prettier for web, ruff for python); project-local binaries win
local web = { "prettier" }
util.setup("conform", {
    formatters_by_ft = {
        python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
        javascript = web, javascriptreact = web,
        typescript = web, typescriptreact = web,
        vue = web,
        json = web, jsonc = web, css = web, scss = web, html = web,
        yaml = web, markdown = web,
        lua = { "stylua" },
    },
})
vim.keymap.set({ "n", "v" }, "<F3>", function()
    require("conform").format({ async = true, lsp_format = "fallback" })
end)

-- Diagnostics like VS Code (squiggles + inline message + float)
vim.diagnostic.config({
    virtual_text = { source = "if_many", spacing = 2 },
    severity_sort = true,
    underline = true,
    float = { source = true, border = "single" },
})
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("DevtoolsLsp", { clear = true }),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        local function map(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = ev.buf }) end
        map("gd", vim.lsp.buf.definition)
        map("gD", vim.lsp.buf.declaration)
        map("gi", vim.lsp.buf.implementation)
        map("gy", vim.lsp.buf.type_definition)
        map("<F12>", vim.lsp.buf.definition)
        map("<S-F12>", vim.lsp.buf.references)
        map("<leader>rn", vim.lsp.buf.rename)
        map("<leader>ca", vim.lsp.buf.code_action)
        map("<leader>S", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end)
        map("<leader>cr", function() require("telescope.builtin").lsp_references() end)
        map("<leader>ci", function()
            vim.lsp.buf.code_action({
                context = { only = { "source.organizeImports" }, diagnostics = {} },
                apply = true,
            })
        end)

        -- highlight other uses of symbol under cursor
        if client:supports_method("textDocument/documentHighlight") then
            local g = vim.api.nvim_create_augroup("DevtoolsHighlight" .. ev.buf, { clear = true })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                group = g, buffer = ev.buf, callback = vim.lsp.buf.document_highlight })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                group = g, buffer = ev.buf, callback = vim.lsp.buf.clear_references })
        end
    end,
})

-- Git hunks
util.setup("gitsigns", {
    on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = buf }) end
        map("]h", function() gs.nav_hunk("next") end)
        map("[h", function() gs.nav_hunk("prev") end)
        map("<leader>vp", gs.preview_hunk)
        map("<leader>vr", gs.reset_hunk)
        map("<leader>vb", function() gs.blame_line({ full = true }) end)
    end,
})
