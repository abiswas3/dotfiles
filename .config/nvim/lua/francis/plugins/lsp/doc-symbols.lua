-- Aerial: Document symbol outline sidebar (Markdown headings, functions, etc.).
-- Treesitter supplies symbols without requiring an attached language server.
return {
    'stevearc/aerial.nvim',
    opts = {},
    dependencies = {
        'nvim-treesitter/nvim-treesitter',
        'nvim-tree/nvim-web-devicons',
    },
    keys = {
        { '<leader>so', '<cmd>AerialToggle!<CR>', desc = 'Toggle symbol outline' },
    },
}
