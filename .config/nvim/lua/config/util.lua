local M = {}

local function report(msg)
    vim.schedule(function() vim.notify(msg, vim.log.levels.ERROR) end)
end

-- require a module; on failure notify and return nil instead of aborting the config
function M.try_require(name)
    local ok, mod = pcall(require, name)
    if not ok then
        report("config: failed to load '" .. name .. "':\n" .. tostring(mod))
        return nil
    end
    return mod
end

-- require(plugin).setup(opts), tolerating a missing plugin or a bad setup
function M.setup(name, opts)
    local mod = M.try_require(name)
    if not mod or type(mod.setup) ~= "function" then return nil end
    local ok, err = pcall(mod.setup, opts)
    if not ok then report("config: setup of '" .. name .. "' failed:\n" .. tostring(err)) end
    return mod
end

-- Is the network reachable? Cached; used to skip installers when offline.
local online
function M.online()
    if online ~= nil then return online end
    if vim.fn.executable("getent") == 0 then
        online = true
    else
        local ok, r = pcall(function()
            return vim.system({ "getent", "hosts", "github.com" }):wait(1500)
        end)
        online = ok and r.code == 0
    end
    return online
end

return M
