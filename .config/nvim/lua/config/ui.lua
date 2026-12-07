-- Native statusline (no plugin): file, git branch, diagnostics, LSP, position
vim.o.winborder = "single"
vim.diagnostic.config({
    signs = { text = {
        [vim.diagnostic.severity.ERROR] = "E",
        [vim.diagnostic.severity.WARN] = "W",
        [vim.diagnostic.severity.INFO] = "I",
        [vim.diagnostic.severity.HINT] = "H",
    } },
})

local M = {}

function M.statusline()
    local parts = { "%f%m%r" }
    local branch = vim.b.gitsigns_head
    if branch and branch ~= "" then table.insert(parts, " (" .. branch .. ")") end

    local d = vim.diagnostic.count(0)
    local sev = vim.diagnostic.severity
    local diag = {}
    for _, x in ipairs({ { sev.ERROR, "E" }, { sev.WARN, "W" }, { sev.INFO, "I" }, { sev.HINT, "H" } }) do
        if d[x[1]] then table.insert(diag, x[2] .. d[x[1]]) end
    end
    if #diag > 0 then table.insert(parts, "  " .. table.concat(diag, " ")) end

    local names = {}
    for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do table.insert(names, c.name) end
    table.insert(parts, "%=")
    if #names > 0 then table.insert(parts, table.concat(names, ",") .. "  ") end
    table.insert(parts, "%y  %l:%c  %p%%")
    return table.concat(parts)
end

vim.o.statusline = "%!v:lua.require'config.ui'.statusline()"
return M
