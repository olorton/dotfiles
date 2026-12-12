vim.cmd("source ~/.vimrc_basic")
require("options")
require("commands")

print(vim.version())
if not (vim.fn.has("nvim-0.12.0-dev")) then
    print("this is something")
end

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup("plugins", {
    change_detection = {
        enabled = true,
    },
    checker = {
        -- automatically check for plugin updates
        enabled = false,
        concurrency = nil, ---@type number? set to 1 to check for updates very slowly
        notify = true, -- get a notification when new updates are found
        frequency = 8640, -- check for updates every 6 days
        check_pinned = false, -- check for pinned packages that can't be updated
    },
})

require("keymaps")
require("file_specific")

-- Machine-local settings (git-ignored), loaded last so they override the above
if (vim.uv or vim.loop).fs_stat(vim.fn.stdpath("config") .. "/lua/local.lua") then
    require("local")
end
