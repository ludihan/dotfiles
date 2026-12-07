-- Per-filetype indentation. Edit this table instead of adding ftplugin files.
-- width = spaces/tab width; tabs = true to indent with real tabs.
local two = { width = 2 }
local tabs4 = { width = 4, tabs = true }

local by_ft = {
    -- 2 spaces
    two_spaces = {
        "cabal", "cabalproject", "css", "scss", "dart", "haskell",
        "html", "htmldjango", "javascript", "javascriptreact", "typescript",
        "typescriptreact", "vue", "json", "jsonc", "lua", "nix", "scala", "yaml", "yml",
    },
    -- real tabs, width 4
    tabs_4 = { "go", "templ" },
}

local rules = {}
for _, ft in ipairs(by_ft.two_spaces) do rules[ft] = two end
for _, ft in ipairs(by_ft.tabs_4) do rules[ft] = tabs4 end
rules.make = { tabs = true } -- keep global width

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("FiletypeIndent", { clear = true }),
    pattern = vim.tbl_keys(rules),
    callback = function(ev)
        local r = rules[ev.match]
        if not r then return end
        vim.bo[ev.buf].expandtab = not r.tabs
        if r.width then
            vim.bo[ev.buf].tabstop = r.width
            vim.bo[ev.buf].softtabstop = r.width
            vim.bo[ev.buf].shiftwidth = r.width
        end
    end,
})
