return {
    'williamboman/mason.nvim',
    dependencies = {
        'williamboman/mason-lspconfig.nvim',
        'neovim/nvim-lspconfig',
    },
    config = function()
        -- import mason
        local mason = require 'mason'

        -- import mason-lspconfig
        local mason_lspconfig = require 'mason-lspconfig'

        -- enable mason and configure icons
        mason.setup {
            ui = {
                icons = {
                    package_installed = '✓',
                    package_pending = '➜',
                    package_uninstalled = '✗',
                },
            },
        }

        mason_lspconfig.setup {
            -- Keep Mason limited to the explicitly supported non-Rust servers.
            -- Rust Analyzer is installed through Rustup and managed by Rustaceanvim.
            ensure_installed = {
                'lua_ls',
                'tinymist',
                'texlab',
            },
            automatic_enable = { 'lua_ls', 'tinymist', 'texlab' },
        }
    end,
}
