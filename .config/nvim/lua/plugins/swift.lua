return {
    {
        "AstroNvim/astrocore",
        optional = true,
        ---@type AstroCoreOpts
        opts = {
            treesitter = { ensure_installed = { "swift" } },
        },
    },
    {
        "AstroNvim/astrolsp",
        optional = true,
        ---@param opts AstroLSPOpts
        opts = function(_, opts)
            opts.formatting = opts.formatting or {}
            -- swiftformat (none-ls) formats Swift. `disabled` may be `true`
            -- (every formatter off), in which case there is no list to extend.
            local disabled = opts.formatting.disabled
            if type(disabled) == "table" then
                opts.formatting.disabled =
                    require("astrocore").list_insert_unique(
                        disabled,
                        { "sourcekit" }
                    )
            end

            opts.servers = require("astrocore").list_insert_unique(
                opts.servers,
                { "sourcekit" }
            )
            return require("astrocore").extend_tbl(opts, {
                config = {
                    -- clangd handles C, C++, Objective-C, and Objective-C++.
                    sourcekit = { filetypes = { "swift" } },
                },
            })
        end,
    },
}
