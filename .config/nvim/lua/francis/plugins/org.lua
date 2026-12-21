local org_dir = vim.fn.expand('~/org')

-- Use Vim highlight groups to set colours
local function apply_org_highlights()
  local links = {
    ['@org.keyword.todo'] = 'Function',
    ['@org.keyword.done'] = 'String',
    ['@org.keyword.face.NEXT'] = 'Identifier',
    ['@org.keyword.face.INPROGRESS'] = 'Number',
    ['@org.keyword.face.FIXME'] = 'PreProc',
    ['@org.timestamp.active'] = 'Special',
    ['@org.agenda.header'] = 'Title',
    ['@org.agenda.today'] = 'Title',
    ['@org.agenda.weekend.today'] = 'Title',
    ['@org.agenda.weekend'] = 'Comment',
    ['@org.agenda.tag'] = 'Comment',
    ['@org.agenda.time_grid'] = 'Comment',
    ['@org.agenda.deadline'] = 'PreProc',
    ['@org.agenda.deadline.upcoming'] = 'Constant',
    ['@org.agenda.scheduled_past'] = 'Constant',
    OrgCalendarToday = 'CursorLine',
    OrgCalendarSelected = 'Visual',
  }

  for group, target in pairs(links) do
    vim.api.nvim_set_hl(0, group, { link = target })
  end
  vim.api.nvim_set_hl(0, '@org.agenda.scheduled', { fg = 'fg' })
end

return {
  'nvim-orgmode/orgmode',
  event = 'VeryLazy',
  ft = { 'org' },
  opts = {
    org_agenda_files = org_dir .. '/*.org',
    org_default_notes_file = org_dir .. '/inbox.org',
    org_todo_keywords = { 'TODO', 'NEXT', 'INPROGRESS', 'FIXME', '|', 'DONE' },
    -- Register a separate face for each state linked above.
    org_todo_keyword_faces = {
      NEXT = ':weight bold',
      INPROGRESS = ':weight bold',
      FIXME = ':weight bold',
    },
    win_split_mode = 'float',
    win_border = 'rounded',
    mappings = {
      org = { org_set_tags_command = '<leader>oT' },
      agenda = { org_agenda_set_tags = '<leader>oT' },
    },
  },
  config = function(_, opts)
    require('orgmode').setup(opts)
    apply_org_highlights()
    vim.api.nvim_create_autocmd('ColorScheme', {
      group = vim.api.nvim_create_augroup('FrancisOrgHighlights', { clear = true }),
      callback = apply_org_highlights,
    })
  end,
}
