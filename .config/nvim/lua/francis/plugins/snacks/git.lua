return {
  'folke/snacks.nvim',
  keys = {
    { '<leader>gs', function() Snacks.picker.git_status() end, desc = 'Git status' },
    { '<leader>gD', function() Snacks.picker.git_diff() end, desc = 'Git diff' },
    { '<leader>gb', function() Snacks.picker.git_branches() end, desc = 'Git branches' },
    { '<leader>gc', function() Snacks.picker.git_log() end, desc = 'Git commit history' },
    { '<leader>gf', function() Snacks.picker.git_files() end, desc = 'Git tracked files' },
    { '<leader>gB', function() Snacks.git.blame_line() end, desc = 'Git blame line' },
  },
}
