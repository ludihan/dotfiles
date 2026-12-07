-- :ConfigDoctor lists external programs this config relies on and whether they are found
local checks = {
    { "git", "git integration, vim.pack" },
    { "rg", "Telescope live_grep" },
    { "tree-sitter", "building treesitter parsers" },
    { "gcc", "building treesitter parsers (or cc/clang)", alt = { "cc", "clang" } },
    { "node", "vtsls, eslint, prettier" },
    { "npm", "Mason JS-based tools" },
    { "python3", "Python" },
    { "go", "gopls" },
    { "cargo", "rust_analyzer" },
    { "rustfmt", "Rust formatting" },
}

vim.api.nvim_create_user_command("ConfigDoctor", function()
    local lines = {}
    for _, c in ipairs(checks) do
        local found = vim.fn.executable(c[1]) == 1
        for _, a in ipairs(c.alt or {}) do found = found or vim.fn.executable(a) == 1 end
        table.insert(lines, string.format("%s %-12s %s", found and "OK     " or "MISSING", c[1], c[2]))
    end
    vim.notify(table.concat(lines, "\n"))
end, {})
