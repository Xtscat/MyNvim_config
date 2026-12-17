-- modules/ui/spec.lua
--
-- Look and layout: colorscheme, statusline, winbar, tabline, scrollbar,
-- window management (edgy) and terminal (toggleterm).
-- (Indent guides and cursorword highlighting now live in modules/snacks;
-- delayed cursorline lives in core/autocmds.lua.)

local C = "modules.ui.config"
local function cfg(fn)
    return function() require(C)[fn]() end
end

return {
    -- colorscheme (day/night switch)
    { "JManch/sunset.nvim", lazy = false, priority = 1000, config = cfg("sunset") },
    -- day: catppuccin's engine carrying a One Half Light palette (see
    -- modules/ui/themes/onehalf_latte.lua) -- catppuccin has by far the widest
    -- plugin/treesitter/LSP coverage, the colours are ours. `edge` stays
    -- installed as the fallback day theme (M.theme_day_edge). night:
    -- navarasu/onedark.
    { "catppuccin/nvim", name = "catppuccin", lazy = false, config = cfg("catppuccin") },
    { "sainnhe/edge", lazy = false },
    { "navarasu/onedark.nvim", lazy = false },

    -- widgets
    -- mini.icons replaces nvim-web-devicons via its built-in mock, covering
    -- files, directories, filetypes and LSP kinds with consistent theme highlights.
    {
        "nvim-mini/mini.icons",
        lazy = true,
        init = function()
            package.preload["nvim-web-devicons"] = function()
                require("mini.icons").mock_nvim_web_devicons()
                return package.loaded["nvim-web-devicons"]
            end
        end,
        opts = {},
    },
    { "folke/which-key.nvim", opts = {} },
    { "nvim-lualine/lualine.nvim", config = cfg("lualine") },
    { "Bekaboo/dropbar.nvim", config = cfg("dropbar") },
    { "romgrk/barbar.nvim", config = cfg("barbar") },
    { "petertriho/nvim-scrollbar", config = cfg("scrollbar") },

    -- window / terminal
    {
        "folke/edgy.nvim",
        init = function() vim.opt.splitkeep = "screen" end,
        config = cfg("edgy"),
    },
    { "akinsho/toggleterm.nvim", version = "*", config = cfg("toggleterm") },
}
