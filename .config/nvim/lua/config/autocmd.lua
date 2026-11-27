vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method('textDocument/formatting') then
            vim.keymap.set("n", "<F2>", function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
                vim.print("inlay_hint", vim.lsp.inlay_hint.is_enabled())
            end
            )
        end
    end,
})

-- Reload files changed outside nvim (git checkout, formatters, etc.)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
    callback = function()
        if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then vim.cmd("checktime") end
    end,
})

-- Restore last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function(ev)
        local m = vim.api.nvim_buf_get_mark(ev.buf, '"')
        if m[1] > 0 and m[1] <= vim.api.nvim_buf_line_count(ev.buf) then pcall(vim.api.nvim_win_set_cursor, 0, m) end
    end,
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() vim.hl.on_yank() end,
})

-- Create missing parent directories on save
vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function(ev)
        if ev.match:match("^%w%w+:[\\/][\\/]") then return end
        vim.fn.mkdir(vim.fn.fnamemodify(ev.match, ":p:h"), "p")
    end,
})

-- Keep splits equal when the terminal is resized
vim.api.nvim_create_autocmd("VimResized", { command = "wincmd =" })

-- q closes help/quickfix/man windows
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "help", "qf", "man", "checkhealth" },
    callback = function(ev) vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true }) end,
})
