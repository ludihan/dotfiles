local util = require("config.util")
util.setup("mason")
util.setup("mason-lspconfig", {
    -- skip installs when offline so startup stays quiet and fast
    ensure_installed = not util.online() and {} or {
        -- 'julials',
        'clangd',
        'gopls',
        -- 'hls,',
        -- 'nil_ls',
        'rust_analyzer',
        -- 'qmlls',
        'tinymist',
        "cssls",
        "somesass_ls",
        "emmet_language_server",
        "html",
        "templ",
        -- "htmx",
        "lua_ls",
        "basedpyright",
        "ruff",
        "eslint",
        "tombi",
        "templ",
        "vtsls",
        -- "elixirls",
        -- "erlangls",
        "vue_ls",
        "svelte",
        "bashls",
        "jsonls",
        "dockerls",
        "docker_compose_language_service",
        "marksman",
        "yamlls",
        'tailwindcss',
        'ols',
        -- 'eslint-lsp',
        -- 'dartls',
        -- 'elp',
        -- "omnisharp"
        -- 'metals'
    },
    automatic_enable = { exclude = { "ts_ls" } },
})

-- Python env detection: $VIRTUAL_ENV, then .venv/venv/env walking up from the
-- project root (covers uv, poetry in-project, plain venv, and monorepos).
local function find_venv(root)
    local active = vim.env.VIRTUAL_ENV
    if active and vim.uv.fs_stat(active .. "/bin/python") then return active end
    for dir in vim.fs.parents(root .. "/x") do
        for _, name in ipairs({ ".venv", "venv", "env" }) do
            local p = dir .. "/" .. name
            if vim.uv.fs_stat(p .. "/bin/python") then return p end
        end
    end
end

vim.lsp.config("basedpyright", {
    before_init = function(_, config)
        local root = config.root_dir or vim.fn.getcwd()
        local venv = find_venv(root)
        if venv then
            config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
                python = { pythonPath = venv .. "/bin/python" },
            })
        end
    end,
})
