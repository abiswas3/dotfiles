-- Alpha: Startup dashboard screen shown when opening nvim with no files.
-- Provides quick-access buttons to common actions (find files, restore session, etc.)
return {
    'goolord/alpha-nvim',
    event = 'VimEnter',
    config = function()
        local alpha = require 'alpha'
        local dashboard = require 'alpha.themes.dashboard'

        dashboard.section.header.val = {
            '                                                     ',
            '  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ',
            '  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ',
            '  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ',
            '  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ',
            '  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ',
            '  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ',
            '                                                     ',
        }

        dashboard.section.buttons.val = {
            dashboard.button('e', '  > New File', '<cmd>ene<CR>'),
            dashboard.button('SPC ee', '  > Toggle file explorer', '<cmd>NvimTreeToggle<CR>'),
            dashboard.button('SPC ff', '󰱼 > Find File', '<cmd>lua Snacks.picker.files()<CR>'),
            dashboard.button('SPC fs', '  > Find Word', '<cmd>lua Snacks.picker.grep()<CR>'),
            dashboard.button('SPC wr', '󰁯  > Restore Session', '<cmd>SessionRestore<CR>'),
            dashboard.button('q', ' > Quit NVIM', '<cmd>qa<CR>'),
        }

        alpha.setup(dashboard.opts)

        vim.cmd [[autocmd FileType alpha setlocal nofoldenable]]
    end,
}
