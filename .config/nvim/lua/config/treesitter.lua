-- Treesitter parser management:
--  * `ensure` parsers are installed in the background at startup
--  * any other parser nvim-treesitter offers is installed silently the first
--    time you open that filetype (no prompts); failures are reported once
--  * highlighting/indent start automatically once the parser exists
--  * filetype -> parser name differences (typescriptreact -> tsx) are handled
local ts = require("nvim-treesitter")
local util = require("config.util")

local ensure = {
    "lua", "vim", "vimdoc", "query", "python", "javascript", "typescript", "tsx",
    "vue", "scss",
    "json", "html", "css", "go", "gomod", "gosum", "rust", "c", "cpp",
    "typst", "markdown", "markdown_inline", "bash", "yaml", "toml", "dockerfile",
    "regex", "diff", "gitcommit",
}
-- parsers you never want auto-installed
local skip = {}

local installed, available, attempted = {}, {}, {}

local function refresh()
    installed = {}
    for _, l in ipairs(ts.get_installed()) do installed[l] = true end
end
refresh()
for _, l in ipairs(ts.get_available()) do available[l] = true end

local function start(buf, lang)
    if not vim.api.nvim_buf_is_valid(buf) then return end
    if pcall(vim.treesitter.start, buf, lang) then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

local function lang_of(buf)
    return vim.treesitter.language.get_lang(vim.bo[buf].filetype)
end

-- install asynchronously, then run cb
local function install(langs, cb)
    local ok, task = pcall(ts.install, langs, { summary = false })
    if not ok then
        vim.notify("treesitter: install failed: " .. tostring(task), vim.log.levels.WARN)
        return
    end
    local function done() refresh(); cb() end
    if type(task) == "table" and task.await then
        task:await(done)
    else
        vim.defer_fn(done, 20000)
    end
end

-- (re)attach to every loaded buffer whose parser is now available
local function attach_all()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
            local lang = lang_of(buf)
            if lang and installed[lang] and not vim.treesitter.highlighter.active[buf] then
                start(buf, lang)
            end
        end
    end
end

-- only request parsers nvim-treesitter actually supports (avoids "unsupported language" warnings)
local missing = vim.tbl_filter(function(l) return available[l] and not installed[l] end, ensure)
if #missing > 0 and util.online() then install(missing, attach_all) end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterAuto", { clear = true }),
    desc = "Start treesitter, installing the parser on first use",
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then return end
        if installed[lang] then
            start(ev.buf, lang)
        elseif available[lang] and not skip[lang] and not attempted[lang] and util.online() then
            attempted[lang] = true
            vim.notify("treesitter: installing " .. lang .. " parser...")
            install({ lang }, function()
                if installed[lang] then attach_all()
                else vim.notify("treesitter: could not install " .. lang, vim.log.levels.WARN) end
            end)
        end
    end,
})
