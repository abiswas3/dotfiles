local function pick_snippet()
  local luasnip = require 'luasnip'
  local items = {}
  local buffer_filetype = vim.bo.filetype

  for filetype, snippets in pairs(luasnip.available(function(snippet) return snippet end)) do
    for _, snippet in ipairs(snippets) do
      -- Pattern triggers need typed text to supply their captures.
      if not snippet.hidden and not snippet.regTrig then
        local description = table.concat(snippet.description, ' ')
        items[#items + 1] = {
          text = table.concat({ snippet.trigger, snippet.name, description, filetype }, ' '),
          snippet_id = snippet.id,
          trigger = snippet.trigger,
          name = snippet.name,
          filetype = filetype,
          resolve = function(item)
            local ok, text = pcall(function()
              local docstring = luasnip.get_id_snippet(item.snippet_id):get_docstring()
              return type(docstring) == 'table' and table.concat(docstring, '\n') or docstring
            end)
            item.preview = {
              text = ok and text or description,
              ft = item.filetype == 'all' and buffer_filetype or item.filetype,
              loc = false,
            }
          end,
        }
      end
    end
  end
  table.sort(items, function(a, b) return a.text:lower() < b.text:lower() end)

  Snacks.picker {
    title = 'Snippets',
    items = items,
    main = { current = true },
    format = function(item)
      return { { item.trigger, 'Special' }, { '  ' .. item.name }, { '  ' .. item.filetype, 'Comment' } }
    end,
    preview = 'preview',
    confirm = function(picker, item)
      if not item then return end
      local snippet = luasnip.get_id_snippet(item.snippet_id)
      if not snippet or snippet.invalidated then
        vim.notify('Snippet changed. Reopen the snippet picker.', vim.log.levels.WARN)
        return
      end
      picker:close()
      vim.schedule(function() luasnip.snip_expand(snippet) end)
    end,
  }
end

return {
  'folke/snacks.nvim',
  keys = {
    { '<leader>ms', pick_snippet, desc = 'Browse snippets' },
  },
}
