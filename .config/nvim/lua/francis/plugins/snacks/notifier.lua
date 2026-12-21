-- ai made
return {
  'folke/snacks.nvim',
  opts = {
    notifier = {
      enabled = true,
      timeout = 3000, -- Milliseconds before the popup hides
      width = { min = 40, max = 0.4 },
      height = { min = 1, max = 0.6 },
      margin = { top = 0, right = 1, bottom = 0 },
      padding = true,
      gap = 0,
      sort = { 'level', 'added' },
      level = vim.log.levels.TRACE,
      icons = {
        error = ' ',
        warn = ' ',
        info = ' ',
        debug = ' ',
        trace = ' ',
      },
      keep = function()
        return vim.fn.getcmdpos() > 0
      end,
      style = 'compact', -- Also accepts 'minimal' or 'fancy'
      top_down = true,
      date_format = '%R',
      more_format = ' ↓ %d lines ',
      refresh = 50, -- Milliseconds between refreshes
    },
  },
  config = function(_, opts)
    require('snacks').setup(opts)

    local progress_by_client = vim.defaulttable()
    vim.api.nvim_create_autocmd('LspProgress', {
      group = vim.api.nvim_create_augroup('SnacksLspProgress', { clear = true }),
      pattern = { 'begin', 'report', 'end' },
      callback = function(event)
        local params = event.data.params
        local tasks = progress_by_client[event.data.client_id]
        tasks[params.token] = params.value.kind ~= 'end' and params.value or nil

        local lines = {}
        for client_id, active_tasks in pairs(progress_by_client) do
          local client = vim.lsp.get_client_by_id(client_id)
          if client and not client:is_stopped() and next(active_tasks) then
            for _, progress in pairs(active_tasks) do
              local message = progress.title
              if progress.message and progress.message ~= '' then
                message = message and (message .. ' · ' .. progress.message) or progress.message
              end
              message = message or 'Working…'
              if progress.percentage then
                message = ('%s (%d%%)'):format(message, progress.percentage)
              end
              lines[#lines + 1] = client.name .. ' · ' .. message
            end
          else
            progress_by_client[client_id] = nil
          end
        end
        table.sort(lines)

        local done = #lines == 0
        vim.notify(done and 'All tasks complete' or table.concat(lines, '\n'), vim.log.levels.INFO, {
          id = 'lsp_progress',
          title = 'LSP Progress',
          icon = done and '✓' or nil,
        })
      end,
    })
  end,
}
