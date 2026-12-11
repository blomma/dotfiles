return {
    {
        "nvim-neo-tree/neo-tree.nvim",
        -- Replace sources; preserve AstroNvim's event-handler merging.
        opts_extend = { "event_handlers" },
        opts = {
            sources = { "filesystem", "buffers", "git_status" },
            enable_git_status = true,
            enable_diagnostics = true,
            filesystem = {
                filtered_items = {
                    visible = true, -- show filtered entries with different styling
                    hide_dotfiles = false,
                    hide_gitignored = false, -- Show gitignored files
                    hide_by_name = {
                        ".DS_Store",
                        "thumbs.db",
                    },
                },
                follow_current_file = {
                    enabled = true,
                },
            },
            default_component_configs = {
                indent = {
                    with_markers = true,
                },
            },
        },
    },
    {
        "AstroNvim/astrocore",
        ---@param opts AstroCoreOpts
        opts = function(_, opts)
            -- AstroNvim lazy-loads Neo-tree when a directory is entered and
            -- then fires the `NeoTree_NetrwDeferred` group to hijack it, but
            -- Neo-tree no longer defines that group (the call is pcall'd, so
            -- it fails silently). `:e <dir>` before Neo-tree had loaded then
            -- showed Nvim 0.13's builtin `dir` listing instead of Neo-tree.
            -- Hijack the directory buffer directly once Neo-tree is loaded.
            opts.autocmds.neotree_start = {
                {
                    event = "BufEnter",
                    desc = "Open Neo-Tree when entering a directory",
                    callback = function(args)
                        if package.loaded["neo-tree"] then return true end
                        local stats =
                            vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
                        if stats and stats.type == "directory" then
                            require("lazy").load {
                                plugins = { "neo-tree.nvim" },
                            }
                            require("neo-tree.setup.netrw").hijack()
                            return true
                        end
                    end,
                },
            }
        end,
    },
}
