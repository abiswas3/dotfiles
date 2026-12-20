return {
  'folke/snacks.nvim',
  opts = {
    gh = {
      enabled = true,
      keys = {
        select = { '<cr>', 'gh_actions', desc = 'Select Action' },
        edit = { 'i', 'gh_edit', desc = 'Edit' },
        comment = { 'a', 'gh_comment', desc = 'Add Comment' },
        close = { 'c', 'gh_close', desc = 'Close' },
        reopen = { 'o', 'gh_reopen', desc = 'Reopen' },
      },
      wo = {
        breakindent = true,
        wrap = true,
        showbreak = '',
        linebreak = true,
        number = false,
        relativenumber = false,
        foldexpr = 'v:lua.vim.treesitter.foldexpr()',
        foldmethod = 'expr',
        concealcursor = 'n',
        conceallevel = 2,
        list = false,
      },
      diff = { min = 4, wrap = 80 },
      scratch = { height = 15 },
    },
    picker = {
      sources = {
        gh_issue = { state = 'open', live = true },
        gh_pr = { state = 'open', live = true },
      },
    },
  },
  keys = {
    { '<leader>gi', function() Snacks.picker.gh_issue() end, desc = 'GitHub issues (open)' },
    { '<leader>gI', function() Snacks.picker.gh_issue { state = 'all' } end, desc = 'GitHub issues (all)' },
    { '<leader>gr', function() Snacks.picker.gh_pr() end, desc = 'GitHub pull requests (open)' },
    { '<leader>gR', function() Snacks.picker.gh_pr { state = 'all' } end, desc = 'GitHub pull requests (all)' },
  },
}
