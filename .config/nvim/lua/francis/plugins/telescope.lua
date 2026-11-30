-- Telescope: Fuzzy finder for files, grep, LSP symbols, and more.
-- <leader>ff find files, <leader>fs live grep, <leader>fc grep word under cursor,
-- <leader>ft find TODOs, <leader>fk keymaps, <leader>mt insert markdown template,
-- <leader>fb search library.bib and copy entries into the project's .bib (see francis/bibpicker.lua).
return {
    'nvim-telescope/telescope.nvim',
    dependencies = {
        'nvim-lua/plenary.nvim',
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
        'nvim-tree/nvim-web-devicons',
        'folke/todo-comments.nvim',
    },
    config = function()
        local telescope = require 'telescope'
        local actions = require 'telescope.actions'

        telescope.setup {
            defaults = {
                path_display = { 'smart' },
                mappings = {
                    i = {
                        ['<C-k>'] = actions.move_selection_previous,
                        ['<C-j>'] = actions.move_selection_next,
                        ['<C-q>'] = actions.send_selected_to_qflist + actions.open_qflist,
                        ['<C-v>'] = actions.select_vertical,
                        ['<C-x>'] = actions.select_horizontal,
                    },
                },
            },
        }

        telescope.load_extension 'fzf'

        -- Insert a markdown template from templates/markdown/
        local function insert_template()
            local template_dir = vim.fn.stdpath 'config' .. '/templates/markdown'
            vim.fn.mkdir(template_dir, 'p')

            require('telescope.builtin').find_files {
                prompt_title = 'Select Template',
                cwd = template_dir,
                attach_mappings = function(prompt_bufnr)
                    actions.select_default:replace(function()
                        local selection = require('telescope.actions.state').get_selected_entry()
                        if not selection then
                            return
                        end
                        actions.close(prompt_bufnr)

                        local template = vim.fn.readfile(selection.path)
                        vim.api.nvim_buf_set_lines(0, 0, -1, false, template)

                        local today = os.date '%Y-%m-%d'
                        vim.cmd('silent! %s/\\${\\d\\+:' .. today .. '}/' .. today .. '/ge')
                        vim.cmd 'normal! gg'
                        vim.fn.search('${1:', 'c')
                    end)
                    return true
                end,
            }
        end

        local keymap = vim.keymap
        keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { desc = 'Fuzzy find files in cwd' })
        keymap.set('n', '<leader>fF', function()
            require('telescope.builtin').find_files { no_ignore = true, hidden = true }
        end, { desc = 'Find Files (no ignore)' })
        keymap.set('n', '<leader>fr', '<cmd>Telescope oldfiles<cr>', { desc = 'Fuzzy find recent files' })
        keymap.set('n', '<leader>fs', '<cmd>Telescope live_grep<cr>', { desc = 'Find string in cwd' })
        keymap.set('n', '<leader>fc', '<cmd>Telescope grep_string<cr>', { desc = 'Find string under cursor in cwd' })
        keymap.set('n', '<leader>ft', '<cmd>TodoTelescope keywords=TODO,#TODO<cr>', { desc = 'Find todos' })
        keymap.set('n', '<leader>fx', '<cmd>TodoTelescope keywords=FIXME,HACK,TODO,NOTE,INPROGRESS,NEXT,WARN<cr>', { desc = 'Find fixme groups' })
        keymap.set('n', '<leader>fk', '<cmd>Telescope keymaps<cr>', { desc = 'Show Telescope keymaps' })

        -- Same keys as the removed trouble.nvim and aerial.nvim, now via Telescope / built-in lists
        keymap.set('n', '<leader>xw', '<cmd>Telescope diagnostics<cr>', { desc = 'Workspace diagnostics' })
        keymap.set('n', '<leader>xd', '<cmd>Telescope diagnostics bufnr=0<cr>', { desc = 'Document diagnostics' })
        keymap.set('n', '<leader>xq', '<cmd>copen<cr>', { desc = 'Open quickfix list' })
        keymap.set('n', '<leader>xl', '<cmd>lopen<cr>', { desc = 'Open location list' })
        keymap.set('n', '<leader>xt', '<cmd>TodoTelescope<cr>', { desc = 'Find all todo comments' })
        keymap.set('n', '<leader>so', '<cmd>Telescope lsp_document_symbols<cr>', { desc = 'Document symbols' })
        keymap.set('n', '<leader>mt', insert_template, { desc = 'Insert markdown template' })
        keymap.set('n', '<leader>fm', 'gg/^---$<CR>j', { desc = 'Jump to frontmatter' })
        keymap.set('n', '<leader>fb', function()
            require('francis.bibpicker').open()
        end, { desc = 'Find reference in library.bib' })
    end,
}
