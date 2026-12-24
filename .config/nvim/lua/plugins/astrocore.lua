-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

-- Swedish keyboard mapping support
-- On Swedish keyboards: ö replaces [, ä replaces ]
-- This creates alias mappings for all bracket-based navigation commands
-- to work naturally with Swedish keyboard layouts while preserving all
-- original functionality (counts, buffer-local actions, etc.)

local motion_modes = { "n", "x", "o" }

-- Each entry: { "[command", "]command", "previous desc", "next desc" }
-- Optional: modes = { "n", "x", "o" } to specify which modes get the mapping
local bracket_pairs = {
    -- Buffer navigation
    { "[b", "]b", "Previous buffer", "Next buffer" },
    { "[B", "]B", "First buffer", "Last buffer" },

    -- Tab navigation
    { "[t", "]t", "Previous tab", "Next tab" },

    -- Quickfix navigation
    { "[q", "]q", "Previous quickfix entry", "Next quickfix entry" },
    { "[Q", "]Q", "First quickfix entry", "Last quickfix entry" },
    { "[<C-Q>", "]<C-Q>", "Previous quickfix file", "Next quickfix file" },

    -- Location list navigation
    { "[l", "]l", "Previous location entry", "Next location entry" },
    { "[L", "]L", "First location entry", "Last location entry" },
    { "[<C-L>", "]<C-L>", "Previous location file", "Next location file" },

    -- Tag navigation
    { "[<C-T>", "]<C-T>", "Previous preview tag", "Next preview tag" },

    -- Diagnostic navigation
    { "[d", "]d", "Previous diagnostic", "Next diagnostic" },
    { "[D", "]D", "First diagnostic", "Last diagnostic" },
    { "[e", "]e", "Previous error", "Next error" },
    { "[w", "]w", "Previous warning", "Next warning" },

    -- Symbol navigation
    { "[y", "]y", "Previous symbol", "Next symbol" },
    { "[Y", "]Y", "Previous higher-level symbol", "Next higher-level symbol" },
    { "[r", "]r", "Previous reference", "Next reference" },
    { "[T", "]T", "Previous TODO comment", "Next TODO comment" },

    -- Git hunk navigation
    { "[g", "]g", "Previous Git hunk", "Next Git hunk" },
    { "[G", "]G", "First Git hunk", "Last Git hunk" },

    -- Motion-based navigation (for normal, visual, operator-pending modes)
    {
        "[k",
        "]k",
        "Previous block start",
        "Next block start",
        modes = motion_modes,
    },
    {
        "[K",
        "]K",
        "Previous block end",
        "Next block end",
        modes = motion_modes,
    },
    {
        "[f",
        "]f",
        "Previous function start",
        "Next function start",
        modes = motion_modes,
    },
    {
        "[F",
        "]F",
        "Previous function end",
        "Next function end",
        modes = motion_modes,
    },
    { "[a", "]a", "Previous argument", "Next argument", modes = motion_modes },
    {
        "[A",
        "]A",
        "Previous argument end or first file",
        "Next argument end or last file",
        modes = motion_modes,
    },
    { "[i", "]i", "Scope top", "Scope bottom", modes = motion_modes },
    {
        "[%",
        "]%",
        "Previous unmatched group",
        "Next unmatched group",
        modes = motion_modes,
    },
    {
        "[c",
        "]c",
        "Previous change or Neogit item",
        "Next change or Neogit item",
        modes = motion_modes,
    },
    {
        "[[",
        "]]",
        "Previous section or plugin item",
        "Next section or plugin item",
        modes = motion_modes,
    },

    -- Tree-sitter node navigation (visual mode only)
    {
        "[n",
        "]n",
        "Previous Treesitter node",
        "Next Treesitter node",
        modes = { "x" },
    },
    {
        "[N",
        "]N",
        "Previous sibling node",
        "Next sibling node",
        modes = { "x" },
    },

    -- Special cases
    { "[<Space>", "]<Space>", "Add empty line above", "Add empty line below" },
}

-- Build bracket_mappings table: mode -> { alias_key -> { target, remap, desc } }
-- Transforms [command to öcommand and ]command to äcommand for Swedish layout
local bracket_mappings = {}
for _, pair in ipairs(bracket_pairs) do
    local target_modes = pair.modes or { "n" }
    local prev_cmd, next_cmd = pair[1], pair[2]
    local prev_desc, next_desc = pair[3], pair[4]

    for _, mode in ipairs(target_modes) do
        -- Initialize mode table with base Swedish bracket mappings
        if not bracket_mappings[mode] then
            bracket_mappings[mode] = {
                ["ö"] = { desc = "Previous" },
                ["ä"] = { desc = "Next" },
            }
        end

        -- Create Swedish keyboard aliases: replace [ with ö, ] with ä
        local prev_alias = prev_cmd:gsub("%[", "ö"):gsub("%]", "ä")
        local next_alias = next_cmd:gsub("%[", "ö"):gsub("%]", "ä")

        -- Map the Swedish keys to the original bracket commands
        bracket_mappings[mode][prev_alias] = {
            prev_cmd,
            remap = true,
            desc = prev_desc,
        }
        bracket_mappings[mode][next_alias] = {
            next_cmd,
            remap = true,
            desc = next_desc,
        }
    end
end

-- Reused so <Leader>k toggles the same floating window.
---@type snacks.win?
local cheatsheet

---@type LazySpec
return {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
        -- Configure core features of AstroNvim
        features = {
            large_buf = { size = 1024 * 256, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
            diagnostics = { virtual_text = false, virtual_lines = true }, -- diagnostic settings on startup
        },
        -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
        diagnostics = {
            virtual_text = false,
            -- Full messages below the cursor line only (<Leader>uV toggles).
            -- Shown on CursorHold, so they follow 'updatetime'. Wrapped, since
            -- 'wrap' is off and the default would scroll them off screen.
            virtual_lines = { current_line = true, overflow = "wrap" },
            -- AstroNvim opens a diagnostic float after ]d/]e/]w jumps, which
            -- repeats what the virtual lines show. `gl` still opens it.
            jump = { on_jump = function() end },
            underline = true,
        },
        -- vim options can be configured here
        options = {
            opt = { -- vim.opt.<key>
                relativenumber = true, -- sets vim.opt.relativenumber
                number = true, -- sets vim.opt.number
                spell = false, -- sets vim.opt.spell
                signcolumn = "yes", -- sets vim.opt.signcolumn to yes
                wrap = false, -- sets vim.opt.wrap
                cmdheight = 0,
                showtabline = 0,
                showcmd = false,
            },
            g = { -- vim.g.<key>
                -- configure global vim variables (vim.g)
                -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
                -- This can be found in the `lua/lazy_setup.lua` file
            },
        },
        -- Mappings can be configured through AstroCore as well.
        -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
        mappings = {
            -- first key is the mode
            n = vim.tbl_extend("force", bracket_mappings.n, {
                -- Nvim 0.13 clears multicursors (`Q`, `zq`) with <C-L>, which
                -- AstroNvim maps to window navigation. <Esc> clears them
                -- instead, and keeps its usual meaning when there are none.
                ["<Esc>"] = {
                    function()
                        local ns =
                            vim.api.nvim_create_namespace "nvim.multicursor"
                        local cursors = vim.api.nvim_buf_get_extmarks(
                            0,
                            ns,
                            0,
                            -1,
                            { limit = 1 }
                        )
                        if #cursors == 0 then return "<Esc>" end
                        return ("<Cmd>call nvim_buf_clear_namespace(0, %d, 0, -1)<CR>"):format(
                            ns
                        )
                    end,
                    expr = true,
                    desc = "Clear multicursors",
                },
                ["<Leader>k"] = {
                    function()
                        if cheatsheet then
                            -- Not `toggle`: it only hides the window, so the
                            -- old text would come back after an edit.
                            if cheatsheet:valid() then
                                return cheatsheet:close()
                            end
                            return cheatsheet:show()
                        end
                        cheatsheet = require("snacks").win {
                            -- A copy, not `file`: that shows the real buffer,
                            -- which stays locked and keeps the close keys.
                            text = function()
                                return vim.fn.readfile(
                                    vim.fs.joinpath(
                                        vim.fn.stdpath "config",
                                        "CHEATSHEET.md"
                                    )
                                )
                            end,
                            ft = "markdown",
                            bo = { modifiable = false },
                            title = " Keymap cheat sheet ",
                            border = true,
                            width = 0.9,
                            max_width = 152,
                            height = 0.9,
                            footer_keys = true,
                            wo = { wrap = true, linebreak = true },
                            keys = {
                                q = "close",
                                ["<Esc>"] = "close",
                                ["<C-c>"] = "close",
                            },
                        }
                    end,
                    desc = "Keymap cheat sheet",
                },

                ["<Leader>gg"] = {
                    "<Cmd>Neogit<CR>",
                    desc = "Open Neogit Tab Page",
                },

                ["<Leader>x"] = { desc = "󰈙 Scratch" },
                ["<Leader>xx"] = {
                    function() require("snacks").scratch() end,
                    desc = "Toggle Scratch Buffer",
                },
                ["<Leader>xs"] = {
                    function() require("snacks").scratch.select() end,
                    desc = "Select Scratch Buffer",
                },
            }),
            x = bracket_mappings.x,
            o = bracket_mappings.o,
        },
    },
}
