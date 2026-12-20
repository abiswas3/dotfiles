local function open_lazygit()
  local cwd = vim.fn.getcwd()
  local root = Snacks.git.get_root(cwd) or Snacks.git.get_root()
  Snacks.lazygit { cwd = root or cwd }
end

return {
  'folke/snacks.nvim',
  init = function()
    vim.api.nvim_create_user_command('LazyGit', open_lazygit, { desc = 'Open LazyGit' })
  end,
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
    { '<leader>lg', open_lazygit, desc = 'LazyGit' },
  },
}
