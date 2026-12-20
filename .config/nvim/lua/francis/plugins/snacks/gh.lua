local function gh_action_with_item(name, desc)
  return {
    desc = desc,
    action = function(picker, item, action)
      if item then
        return require('snacks.picker.source.gh').actions[name].action(picker, item, action)
      end
    end,
  }
end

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
      actions = {
        gh_actions = gh_action_with_item('gh_actions', 'Show available actions'),
        gh_perform_action = gh_action_with_item('gh_perform_action', 'Perform GitHub action'),
      },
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
