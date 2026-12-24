local function selene_configured(path)
    -- follow: since Nvim 0.13 a symlinked selene.toml is type "link" otherwise.
    return #vim.fs.find(
        "selene.toml",
        { path = path, upward = true, type = "file", follow = true }
    ) > 0
end

local is_aarch64 = vim.uv.os_uname().machine == "aarch64"

return {
    {
        "AstroNvim/astrolsp",
        optional = true,
        ---@param opts AstroLSPOpts
        opts = function(_, opts)
            -- StyLua is provided by none-ls; avoid additional Lua formatters.
            -- Appended, since a plain list would replace other files' entries.
            opts.formatting = opts.formatting or {}
            -- `disabled` may be `true` (every formatter off), in which case
            -- there is no list to extend.
            local disabled = opts.formatting.disabled
            if type(disabled) == "table" then
                opts.formatting.disabled =
                    require("astrocore").list_insert_unique(
                        disabled,
                        { "lua_ls" }
                    )
            end

            return require("astrocore").extend_tbl(opts, {
                handlers = { stylua = false },
                config = {
                    lua_ls = {
                        settings = {
                            Lua = {
                                format = { enable = false },
                                hint = {
                                    enable = true,
                                    arrayIndex = "Disable",
                                },
                            },
                        },
                    },
                },
            })
        end,
    },
    {
        "AstroNvim/astrocore",
        optional = true,
        ---@type AstroCoreOpts
        opts = {
            treesitter = { ensure_installed = { "lua", "luap" } },
        },
    },
    {
        "folke/lazydev.nvim",
        optional = true,
        opts = {
            -- types for `snacks.dashboard.*` annotations and the `Snacks` global
            library = {
                { path = "snacks.nvim", words = { "snacks%.", "Snacks" } },
            },
        },
    },
    {
        "jay-babu/mason-null-ls.nvim",
        optional = true,
        opts = function(_, opts)
            if not opts.handlers then opts.handlers = {} end

            if not is_aarch64 then
                opts.handlers.selene = function(source_name, methods)
                    local null_ls = require "null-ls"
                    for _, method in ipairs(methods) do
                        null_ls.register(
                            null_ls.builtins[method][source_name].with {
                                runtime_condition = function(params)
                                    return selene_configured(params.bufname)
                                end,
                            }
                        )
                    end
                end
            end
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        optional = true,
        opts = function(_, opts)
            opts.ensure_installed =
                require("astrocore").list_insert_unique(opts.ensure_installed, {
                    "lua-language-server",
                    "stylua",
                    (not is_aarch64 and "selene") or nil,
                })
        end,
    },
}
