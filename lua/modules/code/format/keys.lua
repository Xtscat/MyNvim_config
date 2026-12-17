-- modules/code/format/keys.lua

local Map = require("utils.map").with_prefix("Format")
local M = {}

function M.register()
    -- Calling conform directly (instead of <cmd>Format) means the keymap works
    -- even before the lazily-loaded plugin has finished loading.
    -- Moved off <C-l> so Neovim 0.13's native multicursor clear / redraw stays intact.
    Map.nmap("<leader>fm", function()
        require("conform").format({ async = true, lsp_format = "fallback" })
    end, "Format Buffer")
end

return M
