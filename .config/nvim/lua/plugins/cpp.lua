local uname = vim.uv.os_uname() or {}
local is_linux_arm = uname.sysname == "Linux"
    and (uname.machine == "aarch64" or vim.startswith(uname.machine, "arm"))

return {
    {
        "AstroNvim/astrolsp",
        optional = true,
        opts = function(_, opts)
            opts.formatting = opts.formatting or {}
            -- clang-format (none-ls) formats what clangd handles, so the result
            -- doesn't depend on the version built into clangd. `disabled` may
            -- be `true` (every formatter off): then there is no list to extend.
            local disabled = opts.formatting.disabled
            if disabled ~= true then
                opts.formatting.disabled =
                    require("astrocore").list_insert_unique(
                        disabled,
                        { "clangd" }
                    )
            end

            opts.config = vim.tbl_deep_extend("keep", opts.config, {
                clangd = {
                    capabilities = {
                        offsetEncoding = "utf-8",
                    },
                },
            })
            if is_linux_arm then
                opts.servers = require("astrocore").list_insert_unique(
                    opts.servers,
                    { "clangd" }
                )
            end
        end,
    },
    {
        "AstroNvim/astrocore",
        optional = true,
        ---@type AstroCoreOpts
        opts = {
            treesitter = {
                ensure_installed = { "cpp", "c", "objc", "cuda" },
            },
        },
    },
    {
        "p00f/clangd_extensions.nvim",
        lazy = true,
        dependencies = { "AstroNvim/astrocore" },
        opts = {
            inlay_hints = {
                inline = true,
            },
            ast = {
                role_icons = {
                    type = "",
                    declaration = "",
                    expression = "",
                    statement = "",
                },
            },
        },
        init = function()
            vim.api.nvim_create_autocmd("LspAttach", {
                desc = "Load clangd_extensions with clangd",
                callback = function(args)
                    if
                        assert(vim.lsp.get_client_by_id(args.data.client_id)).name
                        == "clangd"
                    then
                        require "clangd_extensions"
                        require("astrocore").set_mappings({
                            n = {
                                ["<Leader>lw"] = {
                                    "<Cmd>ClangdSwitchSourceHeader<CR>",
                                    desc = "Switch source/header file",
                                },
                            },
                        }, {
                            buffer = args.buf,
                        })
                    end
                end,
            })
        end,
    },
    {
        "Civitasv/cmake-tools.nvim",
        lazy = true,
        cmd = {
            "CMakeGenerate",
            "CMakeClean",
            "CMakeBuild",
            "CMakeQuickBuild",
            "CMakeInstall",
            "CMakeStopExecutor",
            "CMakeStopRunner",
            "CMakeCloseExecutor",
            "CMakeCloseRunner",
            "CMakeOpenExecutor",
            "CMakeOpenRunner",
            "CMakeOpenCache",
            "CMakeRun",
            "CMakeQuickRun",
            "CMakeRunCurrentFile",
            "CMakeBuildCurrentFile",
            "CMakeLaunchArgs",
            "CMakeSelectBuildType",
            "CMakeSelectKit",
            "CMakeSelectConfigurePreset",
            "CMakeSelectBuildPreset",
            "CMakeSelectTestPreset",
            "CMakeSelectBuildTarget",
            "CMakeSelectLaunchTarget",
            "CMakeTargetSettings",
            "CMakeSettings",
            "CMakeSelectCwd",
            "CMakeSelectBuildDir",
            "CMakeRunTest",
            "CMakeQuickStart",
        },
        init = function(plugin)
            local group = vim.api.nvim_create_augroup("cmake_tools_lazy", {
                clear = true,
            })
            vim.api.nvim_create_autocmd("FileType", {
                group = group,
                desc = "Load CMake tooling only for CMake projects",
                pattern = {
                    "c",
                    "cpp",
                    "objc",
                    "objcpp",
                    "cuda",
                    "cmake",
                },
                callback = function(args)
                    if package.loaded["cmake-tools"] then
                        vim.api.nvim_clear_autocmds { group = group }
                        return
                    end
                    if
                        vim.fs.root(args.buf, {
                            "CMakeLists.txt",
                            "CMakePresets.json",
                        })
                    then
                        require("lazy").load { plugins = { plugin.name } }
                        vim.api.nvim_clear_autocmds { group = group }
                    end
                end,
            })
        end,
        dependencies = {
            "jay-babu/mason-nvim-dap.nvim",
        },
        opts = {},
    },
    {
        "jay-babu/mason-null-ls.nvim",
        optional = true,
        opts = function(_, opts)
            if not opts.handlers then opts.handlers = {} end

            -- Registered automatically once Mason has clang-format installed.
            -- The builtin leaves out Objective-C, and claims C#, which only
            -- CSharpier may format.
            opts.handlers.clang_format = function()
                local null_ls = require "null-ls"
                null_ls.register(null_ls.builtins.formatting.clang_format.with {
                    extra_filetypes = { "objc", "objcpp" },
                    disabled_filetypes = { "cs" },
                })
            end
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        optional = true,
        opts = function(_, opts)
            local tools = { "clang-format", "codelldb" }
            if not is_linux_arm then table.insert(tools, "clangd") end
            opts.ensure_installed = require("astrocore").list_insert_unique(
                opts.ensure_installed,
                tools
            )
        end,
    },
}
