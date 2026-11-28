-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- Neovim 0.12's redesigned message and cmdline UI (experimental). With
-- cmdheight = 0 the legacy UI raises a "Press ENTER" prompt whenever messages
-- need more than one line; ui2 collapses them behind a `[+x]` indicator
-- instead. `g<` shows recent messages in full.
local ui2 = require "vim._core.ui2"
ui2.enable {}

-- Loading a session closes every window, ui2's hidden message windows too, and
-- ends with an `:edit`. Its LSP detach redraws, and ui2 then tries to reopen its
-- windows while the buffer is closing, failing with E1159 ("Cannot open a float
-- when closing the buffer"). Reopen them before that `:edit`.
require("resession").add_hook("post_load", function() ui2.check_targets() end)

-- Code lenses are drawn on a virtual line above their line, padded with one
-- space per byte up to where the server's lens range starts. Roslyn starts it
-- at the member's name, so "3 references" floats right of `public void`, and
-- tab indentation is undercounted. Neovim has no option for this, so wrap the
-- (private) codelens provider and re-pad freshly drawn lenses to the line's
-- display indentation, leaving the server's lens data untouched.
do
    require "vim.lsp.codelens" -- registers the provider
    local provider = require("vim.lsp._capability").all.codelens
    local on_win = provider.on_win

    ---@param bufnr integer
    ---@param row integer
    ---@return integer
    local function indent_width(bufnr, row)
        local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
        local ts, width = vim.bo[bufnr].tabstop, 0
        for c in (line or ""):match("^[ \t]*"):gmatch "." do
            width = c == "\t" and width + ts - width % ts or width + 1
        end
        return width
    end

    function provider:on_win(toprow, botrow)
        -- on_win only redraws rows whose lenses changed since the last draw.
        local stale = {}
        for row = toprow, botrow do
            if self.row_version[row] ~= self.version then
                stale[#stale + 1] = row
            end
        end
        on_win(self, toprow, botrow)

        for _, state in pairs(self.client_state) do
            for _, row in ipairs(stale) do
                local marks = vim.api.nvim_buf_get_extmarks(
                    self.bufnr,
                    state.namespace,
                    { row, 0 },
                    { row, 0 },
                    { details = true }
                )
                for _, mark in ipairs(marks) do
                    local id, details = mark[1], mark[4]
                    local virt_lines = details.virt_lines
                    if virt_lines and virt_lines[1] and virt_lines[1][1] then
                        virt_lines[1][1][1] =
                            string.rep(" ", indent_width(self.bufnr, row))
                        vim.api.nvim_buf_set_extmark(
                            self.bufnr,
                            state.namespace,
                            row,
                            0,
                            {
                                id = id,
                                virt_lines = virt_lines,
                                virt_lines_above = details.virt_lines_above,
                                virt_lines_overflow = details.virt_lines_overflow,
                                -- Not reported in details; matches upstream.
                                hl_mode = "combine",
                            }
                        )
                    end
                end
            end
        end
    end
end
