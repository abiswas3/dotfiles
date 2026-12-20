return {
  'folke/snacks.nvim',
  opts = {
    terminal = {
      enabled = true,
      -- shell = vim.o.shell, -- Defaults to Neovim's current shell
      interactive = true,
      win = {
        style = 'terminal',
        position = 'float', -- Override the default bottom split for a plain shell
      },
    },
  },
  keys = {
    {
      '<leader>ot',
      function()
        Snacks.terminal.toggle(nil, {
          win = {
            keys = {
              hide_terminal = { '<leader>ot', 'hide', mode = 't', desc = 'Hide floating terminal' },
            },
          },
        })
      end,
      desc = 'Toggle floating terminal',
    },
  },
}
