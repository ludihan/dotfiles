if vim.fn.has("nvim-0.12") == 0 then
    vim.notify("This config needs Neovim 0.12+ (vim.pack); some parts will be skipped.", vim.log.levels.WARN)
end

-- Load each module independently so one failure cannot take down the rest.
local mods = {
    "plugin", "treesitter", "option", "keymap", "autocmd",
    "lsp", "indent", "devtools", "doctor", "ui", "whichkey",
    "minifiles", -- trial alongside oil.nvim; remove + delete lua/config/minifiles.lua to uninstall
}
for _, m in ipairs(mods) do
    local ok, err = pcall(require, "config." .. m)
    if not ok then
        vim.schedule(function()
            vim.notify("config." .. m .. " failed:\n" .. tostring(err), vim.log.levels.ERROR)
        end)
    end
end
