-- Self-contained mini.files setup (alongside oil.nvim).
-- To remove:
--   1. Remove "minifiles" from `mods` in lua/config/init.lua
--   2. Delete this file (lua/config/minifiles.lua)
--   3. In Neovim, run :lua vim.pack.del({ "mini.files" })

local util = require("config.util")

local ok_pack, pack_err = pcall(vim.pack.add, {
    "https://github.com/nvim-mini/mini.files",
})
if not ok_pack then
    vim.notify("mini.files: vim.pack.add failed (offline?): " .. tostring(pack_err), vim.log.levels.WARN)
end

local mf = util.setup("mini.files", {
    content = {
        -- Plain ASCII prefix (no Nerd Font icons)
        prefix = function(fs_entry)
            return fs_entry.fs_type == "directory" and "+ " or "  ",
                fs_entry.fs_type == "directory" and "MiniFilesDirectory" or "MiniFilesFile"
        end,
    },
    options = {
        -- Keep oil.nvim as the default directory explorer
        use_as_default_explorer = false,
    },
})
if not mf then return end

-- Replace Nerd Font icons in the window footer (dir/file counts & file size) with plain ASCII
local function strip_footer_icons(text)
    return text
        :gsub("󰉋 ", "d:")
        :gsub("󰈙 ", "f:")
        :gsub("󰧮 ", "")
end

vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("MiniFilesNoNerdFont", { clear = true }),
    pattern = "MiniFilesWindowUpdate",
    callback = function(args)
        local config = vim.api.nvim_win_get_config(args.data.win_id)
        if type(config.footer) == "string" then
            config.footer = strip_footer_icons(config.footer)
        elseif type(config.footer) == "table" then
            for _, chunk in ipairs(config.footer) do
                if type(chunk[1]) == "string" then
                    chunk[1] = strip_footer_icons(chunk[1])
                end
            end
        end
        vim.api.nvim_win_set_config(args.data.win_id, config)
    end,
})

vim.keymap.set("n", "<leader>m", function()
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname ~= "" and vim.uv.fs_stat(bufname) then
        mf.open(bufname, false)
    else
        mf.open(vim.uv.cwd(), false)
    end
end, { desc = "Mini.files (current file)" })

vim.keymap.set("n", "<leader>M", function()
    mf.open(vim.uv.cwd(), false)
end, { desc = "Mini.files (cwd)" })
