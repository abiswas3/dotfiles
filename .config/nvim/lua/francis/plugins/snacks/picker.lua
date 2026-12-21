local has_ignore_aware_finder = vim.fn.executable('fd') == 1
  or vim.fn.executable('fdfind') == 1
  or vim.fn.executable('rg') == 1

local function insert_template()
  local directory = vim.fn.stdpath 'config' .. '/templates/markdown'
  local buffer = vim.api.nvim_get_current_buf()
  vim.fn.mkdir(directory, 'p')

  Snacks.picker.files {
    title = 'Select Template',
    cwd = directory,
    main = { current = true },
    confirm = function(picker, item)
      if not item then return end

      local template = table.concat(vim.fn.readfile(Snacks.picker.util.path(item)), '\n')
      picker:close()
      vim.schedule(function()
        if vim.api.nvim_get_current_buf() ~= buffer then return end

        local last_row = vim.api.nvim_buf_line_count(buffer) - 1
        local last_line = vim.api.nvim_buf_get_lines(buffer, last_row, last_row + 1, false)[1]
        require('luasnip').lsp_expand(template, {
          pos = { 0, 0 },
          clear_region = { from = { 0, 0 }, to = { last_row, #last_line } },
        })
      end)
    end,
  }
end

return {
  'folke/snacks.nvim',
  opts = {
    picker = {
      enabled = true,
      ui_select = false,
      layout = {
        cycle = true,
        preset = function()
          return vim.o.columns >= 120 and 'default' or 'vertical'
        end,
      },
      formatters = {
        file = { filename_first = false, truncate = 'center', min_width = 40 },
      },
      sources = {
        files = {
          hidden = false,
          ignored = false,
          -- Apply .gitignore rules in notes folders that are outside a Git repository too.
          args = has_ignore_aware_finder and { '--no-require-git' } or {},
        },
      },
      actions = {
        selected_to_quickfix = function(picker)
          if #picker:selected() > 0 then
            Snacks.picker.actions.qflist(picker)
          else
            picker:close()
            vim.fn.setqflist({}, ' ')
            vim.cmd.copen()
          end
        end,
      },
      win = {
        input = {
          keys = {
            ['<c-j>'] = { 'list_down', mode = { 'i', 'n' } },
            ['<c-k>'] = { 'list_up', mode = { 'i', 'n' } },
            ['<c-q>'] = { 'selected_to_quickfix', mode = { 'i', 'n' } },
            ['<c-v>'] = { 'edit_vsplit', mode = { 'i', 'n' } },
            ['<c-x>'] = { 'edit_split', mode = { 'i', 'n' } },
          },
        },
        list = { keys = { ['<c-q>'] = 'selected_to_quickfix', ['<c-x>'] = 'edit_split' } },
      },
    },
  },
  keys = {
    { '<leader>ff', function() Snacks.picker.files() end,                                 desc = 'Fuzzy find files in cwd' },
    { '<leader>fF', function() Snacks.picker.files { hidden = true, ignored = true } end, desc = 'Find files including hidden and ignored' },
    { '<leader>fr', function() Snacks.picker.recent() end,                                desc = 'Fuzzy find recent files' },
    { '<leader>fs', function() Snacks.picker.grep() end,                                  desc = 'Find string in cwd' },
    {
      '<leader>fc',
      function()
        local word = vim.fn.expand '<cword>'
        Snacks.picker.grep {
          search = word ~= '' and word or '[^[:space:]]',
          regex = word == '',
          live = false,
        }
      end,
      desc = 'Find string under cursor in cwd',
    },
    { '<leader>fk', function() Snacks.picker.keymaps() end,             desc = 'Show keymaps' },
    { '<leader>xq', '<cmd>copen<cr>',                                   desc = 'Open quickfix list' },
    { '<leader>xl', '<cmd>lopen<cr>',                                   desc = 'Open location list' },
    { '<leader>mt', insert_template,                                    desc = 'Insert markdown template' },
    { '<leader>fm', 'gg/^---$<CR>j',                                    desc = 'Jump to frontmatter' },
    { '<leader>fb', function() require('francis.bibpicker').open() end, desc = 'Find reference in library.bib' },
  },
}
