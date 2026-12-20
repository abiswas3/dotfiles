return {
  'folke/snacks.nvim',
  opts = {
    lazygit = {
      enabled = true,
      configure = true,
      config = {
        os = { editPreset = 'nvim-remote' },
        gui = { nerdFontsVersion = '3' },
      },
      theme_path = vim.fn.stdpath('cache') .. '/lazygit-theme.yml',
      theme = {
        [241] = { fg = 'Special' },
        activeBorderColor = { fg = 'MatchParen', bold = true },
        cherryPickedCommitBgColor = { fg = 'Identifier' },
        cherryPickedCommitFgColor = { fg = 'Function' },
        defaultFgColor = { fg = 'Normal' },
        inactiveBorderColor = { fg = 'FloatBorder' },
        optionsTextColor = { fg = 'Function' },
        searchingActiveBorderColor = { fg = 'MatchParen', bold = true },
        selectedLineBgColor = { bg = 'Visual' },
        unstagedChangesColor = { fg = 'DiagnosticError' },
      },
      win = { style = 'lazygit' },
    },
  },
  keys = {
    { '<leader>lg', function() Snacks.lazygit() end, desc = 'LazyGit' },
  },
}
