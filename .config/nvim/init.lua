-- This file simply bootstraps the installation of Lazy.nvim and then calls other files for execution
-- This file doesn't necessarily need to be touched, BE CAUTIOUS editing this file and proceed at your own risk.

-- Nvim's experimental message + cmdline UI (`:h ui2`), enabled first so
-- messages printed while plugins load already go through it.
-- 'cmdheight' is 0, so messages Nvim shows on its own go to the "msg" window
-- (bottom right, gone after 'messagesopt' timeout) instead of each expanding
-- the cmdline until a key is pressed. Output of commands typed on the cmdline
-- (`:ls`, `:map`, errors) still expands the cmdline so it can be read in full.
-- `g<` opens every message in the pager.
require("vim._core.ui2").enable {
    msg = { targets = { default = "msg", typed_cmd = "cmd" } },
}
local lazypath = vim.env.LAZY or vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not (vim.env.LAZY or vim.uv.fs_stat(lazypath)) then
  -- stylua: ignore
  local result = vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
    if vim.v.shell_error ~= 0 then
    -- stylua: ignore
    vim.api.nvim_echo({ { ("Error cloning lazy.nvim:\n%s\n"):format(result), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
        vim.fn.getchar()
        vim.cmd.quit()
    end
end

vim.opt.rtp:prepend(lazypath)

-- validate that lazy is available
if not pcall(require, "lazy") then
  -- stylua: ignore
  vim.api.nvim_echo({ { ("Unable to load lazy from: %s\n"):format(lazypath), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
    vim.fn.getchar()
    vim.cmd.quit()
end

require "lazy_setup"
require "polish"
