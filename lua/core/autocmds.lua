-- core/autocmds.lua

-- Open the file tree and outline on startup.
-- (Behaviour carried over from the previous config; remove lines you dislike.)
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        vim.cmd("Neotree show")
        vim.cmd("Outline")
    end,
})

-- Restore the last cursor position when reopening a file
-- (replaces the archived ethanholz/nvim-lastplace plugin).
local lastplace_exclude_ft = {
    gitcommit = true,
    gitrebase = true,
    svn = true,
    hgcommit = true,
}

vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("CoreLastPlace", { clear = true }),
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].buftype ~= "" or lastplace_exclude_ft[vim.bo[buf].filetype] then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
            vim.cmd("normal! zv")
        end
    end,
})

-- Delayed cursorline in the focused window only: off while moving, lit after
-- 50 ms of rest (replaces the cursorline half of yamatsum/nvim-cursorline;
-- word/reference highlighting now lives in snacks.words).
local cursorline_exclude_ft = {
    bigfile = true,
    ["neo-tree"] = true,
    Outline = true,
    toggleterm = true,
    trouble = true,
}
local cursorline_timer = vim.uv.new_timer()
local cursorline_group = vim.api.nvim_create_augroup("CoreDelayedCursorline", { clear = true })

local function cursorline_allowed(win)
    if not vim.api.nvim_win_is_valid(win) then
        return false
    end
    if vim.api.nvim_win_get_config(win).relative ~= "" then
        return false
    end
    local buf = vim.api.nvim_win_get_buf(win)
    -- Only manage normal file buffers so plugin panels (diffbandit commit panel,
    -- neo-tree, Outline, trouble, terminals, etc.) keep control of their own cursorline.
    return vim.bo[buf].buftype == "" and not cursorline_exclude_ft[vim.bo[buf].filetype]
end

vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "WinEnter", "BufEnter" }, {
    group = cursorline_group,
    callback = function()
        cursorline_timer:stop()
        local win = vim.api.nvim_get_current_win()
        if not cursorline_allowed(win) then
            return
        end
        if vim.wo[win].cursorline then
            vim.wo[win].cursorline = false
        end
        cursorline_timer:start(50, 0, vim.schedule_wrap(function()
            if vim.api.nvim_get_current_win() == win and cursorline_allowed(win) then
                vim.wo[win].cursorline = true
            end
        end))
    end,
})

vim.api.nvim_create_autocmd("WinLeave", {
    group = cursorline_group,
    callback = function()
        cursorline_timer:stop()
        local win = vim.api.nvim_get_current_win()
        if cursorline_allowed(win) and vim.wo[win].cursorline then
            vim.wo[win].cursorline = false
        end
    end,
})
