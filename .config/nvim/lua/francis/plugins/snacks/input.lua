return {
  'folke/snacks.nvim',
  opts = {
    input = {
      enabled = true,
      icon = ' ',
      icon_hl = 'SnacksInputIcon',
      icon_pos = 'left',
      prompt_pos = 'title',
      expand = true,
      win = {
        style = 'input',
        position = 'float',
        relative = 'editor',
        row = 2,
        width = 60,
        height = 1,
        border = true,
        title_pos = 'center',
        backdrop = false,
      },
    },
  },
}
