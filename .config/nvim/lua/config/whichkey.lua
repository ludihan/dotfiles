-- which-key reads your real mappings and shows them when you pause after a prefix.
-- The spec below only adds readable labels/groups to mappings defined elsewhere.
local util = require("config.util")
local wk = util.setup("which-key", {
    preset = "classic",
    -- no Nerd Font: plain-text key names, no icons
    icons = {
        mappings = false,
        breadcrumb = ">>", separator = "->", group = "+",
        -- which-key merges this with its defaults (Nerd Font glyphs), so every key is overridden
        keys = {
            Up = "Up", Down = "Down", Left = "Left", Right = "Right",
            C = "C-", M = "M-", D = "D-", S = "S-",
            CR = "Enter", Esc = "Esc", NL = "NL", BS = "BS", Space = "Space", Tab = "Tab",
            ScrollWheelDown = "ScrollDown", ScrollWheelUp = "ScrollUp",
            F1 = "F1", F2 = "F2", F3 = "F3", F4 = "F4", F5 = "F5", F6 = "F6",
            F7 = "F7", F8 = "F8", F9 = "F9", F10 = "F10", F11 = "F11", F12 = "F12",
        },
    },
})
if not wk then return end

wk.add({
    -- groups
    { "<leader>c", group = "code" },
    { "<leader>v", group = "git hunks" },
    { "g", group = "goto" },

    -- LSP
    { "gd", desc = "Definition" },
    { "gD", desc = "Declaration" },
    { "gi", desc = "Implementation" },
    { "gy", desc = "Type definition" },
    { "<F12>", desc = "Definition" },
    { "<S-F12>", desc = "References" },
    { "<F2>", desc = "Toggle inlay hints" },
    { "<F3>", desc = "Format", mode = { "n", "v" } },
    { "<leader>rn", desc = "Rename" },
    { "<leader>ca", desc = "Code action" },
    { "<leader>ci", desc = "Organize imports" },
    { "<leader>cr", desc = "References (Telescope)" },
    { "<leader>S", desc = "Workspace symbols" },
    { "<leader>e", desc = "Diagnostic float" },
    { "<leader>q", desc = "Diagnostics to loclist" },

    -- git
    { "]h", desc = "Next hunk" },
    { "[h", desc = "Previous hunk" },
    { "<leader>vp", desc = "Preview hunk" },
    { "<leader>vr", desc = "Reset hunk" },
    { "<leader>vb", desc = "Blame line" },
    { "<A-r>", desc = "Neogit" },

    -- find
    { "<leader>f", desc = "Find files" },
    { "<leader>g", desc = "Live grep" },
    { "<leader>b", desc = "Buffers" },
    { "<leader>z", desc = "Help tags" },
    { "<leader>h", desc = "Diagnostics (Telescope)" },
    { "-", desc = "Oil (parent dir)" },

    -- your existing mappings
    { "<leader>w", desc = "Wrap on" },
    { "<leader>W", desc = "Wrap off" },
    { "<leader>y", desc = "Yank to clipboard", mode = { "n", "v" } },
    { "<leader>Y", desc = "Yank line to clipboard", mode = { "n", "v" } },
    { "<leader>p", desc = "Paste from clipboard", mode = { "n", "v" } },
    { "<leader>P", desc = "Paste before from clipboard", mode = { "n", "v" } },
    { "<leader>d", desc = "Delete (no yank)", mode = { "n", "v" } },
    { "<leader>x", desc = "Delete (no yank)", mode = { "n", "v" } },
    { "<leader>a", desc = "Select all" },
    { "<leader>o", desc = "Blank line below" },
    { "<leader>O", desc = "Blank line above" },
    { "<leader>k", desc = "Next loclist item" },
    { "<leader>j", desc = "Previous loclist item" },
    { "<leader>s", desc = "Substitute word" },
    { "<leader>t", desc = "Trim trailing whitespace" },
    { "<C-k>", desc = "Next quickfix item" },
    { "<C-j>", desc = "Previous quickfix item" },
    { "<A-o>", desc = "Next tab" },
    { "<A-i>", desc = "Previous tab" },
    { "<A-O>", desc = "Move tab right" },
    { "<A-I>", desc = "Move tab left" },
    { "<A-e>", desc = "New tab" },
    { "<A-w>", desc = "Close tab" },
    { "<A-t>", desc = "Toggle terminal", mode = { "n", "t" } },
})

-- <leader>? : keys available in the current buffer (includes LSP keys)
vim.keymap.set("n", "<leader>?", function() wk.show({ global = false }) end,
    { desc = "Buffer keymaps" })
vim.api.nvim_create_user_command("Keys", function() wk.show({ global = true }) end, {})
vim.api.nvim_create_user_command("KeysAll", function()
    local ok, b = pcall(require, "telescope.builtin")
    if ok then b.keymaps() else vim.notify("telescope not available", vim.log.levels.WARN) end
end, {})
