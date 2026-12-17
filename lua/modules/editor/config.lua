-- modules/editor/config.lua
--
-- Setup for the editing-experience plugins (no LSP, no UI chrome).

local M = {}

-- neotab: make <Tab> indent when it makes sense, otherwise insert a tab.
function M.neotab()
    require("neotab").setup({
        tabkey = "<Tab>",
        reverse_key = "<S-Tab>",
        act_as_tab = true,
        behavior = "nested",
        -- pairs that make <Tab> "jump out" instead of inserting a tab
        pairs = {
            { open = "(", close = ")" },
            { open = "[", close = "]" },
            { open = "{", close = "}" },
            { open = "'", close = "'" },
            { open = '"', close = '"' },
            { open = "`", close = "`" },
            { open = "<", close = ">" },
            { open = "$", close = "$" },
        },
        exclude = {},
        smart_punctuators = {
            enabled = false,
            semicolon = {
                enabled = false,
                ft = { "cs", "c", "cpp", "java" },
            },
            escape = {
                enabled = false,
                triggers = {},
            },
        },
    })
end

-- nvim-toggler: flip words like true<->false on a keymap.
function M.toggler()
    require("nvim-toggler").setup({
        inverses = {
            ["vim"] = "emacs", -- extra custom pair
        },
        remove_default_keybinds = false,
        remove_default_inverses = false,
        autoselect_longest_match = false,
    })
end

-- auto-save (okuuva/auto-save.nvim): write the buffer on certain events.
function M.autosave()
    local skip_ft = { lua = true, bigfile = true }
    require("auto-save").setup({
        enabled = true,
        trigger_events = {
            immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
            defer_save = { "InsertLeave", "TextChanged" },
            cancel_deferred_save = { "InsertEnter" },
        },
        -- Only save "normal" buffers: skip non-modifiable ones (terminals,
        -- quickfix, ...), lua (so it doesn't save half-edited config) and
        -- "bigfile" -- the filetype snacks gives files above 20MB, which would
        -- otherwise be written on every TextChanged.
        condition = function(buf)
            return vim.bo[buf].modifiable and not skip_ft[vim.bo[buf].filetype]
        end,
        write_all_buffers = true,
        debounce_delay = 135,
    })
end

return M
