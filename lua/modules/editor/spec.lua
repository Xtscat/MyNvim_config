-- modules/editor/spec.lua
--
-- Editing experience that is independent of LSP and of UI chrome.
-- (Search-highlighting keys live in modules/nav.)

local C = "modules.editor.config"
local function cfg(fn)
    return function() require(C)[fn]() end
end

return {
    -- Enhances Neovim's built-in gc/gcc commenting with treesitter context
    { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
    { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
    { "nvim-mini/mini.ai", event = "VeryLazy", opts = {} },
    { "kawre/neotab.nvim", config = cfg("neotab") },
    { "nguyenvukhang/nvim-toggler", config = cfg("toggler") },
    {
        "okuuva/auto-save.nvim",
        -- Explicit directory name so lazy.nvim clones okuuva's fork cleanly instead
        -- of reusing an existing Pocco81/auto-save.nvim checkout on disk.
        name = "okuuva-auto-save.nvim",
        cmd = "ASToggle",
        event = { "InsertLeave", "TextChanged", "BufLeave", "FocusLost" },
        config = cfg("autosave"),
    },
}
