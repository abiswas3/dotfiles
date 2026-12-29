-- LaTeX headings and project-local commands for nvim-cmp. LuaSnip handles
-- argument fields with the same Tab mappings as other snippets.
local M = {}
local cache = {}
local filetypes = { tex = true, plaintex = true, markdown = true }

-- Standard headings share one required title. Leave the optional short
-- title out so the full title is used in the table of contents by default.
local headings = {}
for _, name in ipairs { 'part', 'chapter', 'section', 'subsection', 'subsubsection', 'paragraph', 'subparagraph' } do
    headings[name] = '{$1}'
    headings[name .. '*'] = '{$1}'
end

local classic = { newcommand = true, renewcommand = true, providecommand = true, DeclareRobustCommand = true }
local xparse = { NewDocumentCommand = true, RenewDocumentCommand = true, ProvideDocumentCommand = true, DeclareDocumentCommand = true }
local includes = {
    input = 'tex',
    include = 'tex',
    subfile = 'tex',
    usepackage = 'sty',
    RequirePackage = 'sty',
    documentclass = 'cls',
    LoadClass = 'cls',
}

-- Leave optional arguments with real defaults absent. In particular, inserting
-- [] for \newcommand{\foo}[2][f] would replace f with an empty argument.
local function fields(cmd, text, pos)
    local args = {}
    local function add(open, close)
        args[#args + 1] = open .. '$' .. (#args + 1) .. close
    end
    if classic[cmd] then
        local count, nextpos = text:match('^%s*%[%s*(%d)%s*%]()', pos)
        if not count then
            return ''
        end
        count = tonumber(count)
        local default = text:match('^%s*(%b[])', nextpos)
        if default then
            if default == '[]' then
                add('[', ']')
            end
            count = count - 1
        end
        for _ = 1, count do
            add('{', '}')
        end
    elseif xparse[cmd] then
        local spec = text:match('^%s*(%b{})', pos)
        if not spec then
            return ''
        end
        local i = 2
        while i < #spec do
            local kind = spec:sub(i, i)
            i = i + 1
            if kind == 'm' then
                add('{', '}')
            elseif kind == 'O' then
                local default, nextpos = spec:match('^%s*(%b{})()', i)
                if not default then
                    return ''
                end
                if default == '{}' then
                    add('[', ']')
                end
                i = nextpos
            elseif not kind:match '[%sos+!]' then
                return '' -- unknown signature: complete just the command name
            end
        end
    elseif cmd == 'DeclarePairedDelimiter' then
        add('{', '}')
    elseif cmd == 'DeclarePairedDelimiterX' then
        local count = tonumber(text:match('^%s*%[(%d)%]', pos)) or 1
        for _ = 1, count do
            add('{', '}')
        end
    end
    return table.concat(args)
end

local function project_commands(buf)
    if cache[buf] then
        return cache[buf]
    end
    local path = vim.api.nvim_buf_get_name(buf)
    local main = vim.fn.eval [[get(get(b:, 'vimtex', {}), 'tex', '')]]
    local root = main ~= '' and vim.fs.dirname(main)
        or vim.fs.root(buf, { 'main.tex', 'commands.tex', 'macros.tex', 'preamble.tex', '.git' })
        or vim.fs.dirname(path)
        or vim.fn.getcwd()
    local commands, seen = {}, {}
    local function local_file(file)
        return vim.startswith(file, root .. '/') and (file:match '%.tex$' or file:match '%.sty$' or file:match '%.cls$' or file:match '%.ltx$')
    end

    -- Follow explicit includes, including local packages and classes, without
    -- walking the repository or indexing the system-wide TeX distribution.
    local function scan(file)
        file = vim.fs.normalize(file)
        if seen[file] then
            return
        end
        seen[file] = true
        local lines
        if file == path then
            lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        elseif local_file(file) and vim.fn.filereadable(file) == 1 then
            local ok, content = pcall(vim.fn.readfile, file)
            if not ok then
                return
            end
            lines = content
        else
            return
        end
        for i, line in ipairs(lines) do
            -- A literal \% does not start a comment.
            if line:find '%%' then
                lines[i] = line:gsub('\\\\', '  '):gsub('\\%%', '  '):gsub('%%.*', '')
            end
        end
        local text = table.concat(lines, '\n')
        for cmd, pos in text:gmatch '\\(%a+)%*?%s*()' do
            if classic[cmd] or xparse[cmd] or cmd == 'DeclarePairedDelimiter' or cmd == 'DeclarePairedDelimiterX' then
                local name, after = text:match('^%{%s*\\(%a+)%s*%}()', pos)
                if not name then
                    name, after = text:match('^\\(%a+)%f[^%a@]()', pos)
                end
                if name and not (cmd:match '^[Pp]rovide' and commands[name]) then
                    commands[name] = fields(cmd, text, after)
                end
            elseif includes[cmd] then
                local start = text:match('^%b[]%s*()', pos) or pos
                local names = text:match('^%{([^{}]+)%}', start)
                for name in (names or ''):gmatch '[^,]+' do
                    name = vim.trim(name)
                    if name:match '^[%w_./ -]+$' and not name:match '^/' then
                        if not name:match '%.%a+$' then
                            name = name .. '.' .. includes[cmd]
                        end
                        scan(root .. '/' .. name)
                    end
                end
            end
        end
    end

    if main ~= '' then
        scan(main)
        -- VimTeX also understands imports and subfiles in nested directories.
        for _, src in ipairs(vim.fn.eval 'b:vimtex.get_sources()') do
            scan(root .. '/' .. src)
        end
    else
        for _, src in ipairs { 'main.tex', 'preamble.tex', 'macros.tex', 'commands.tex' } do
            scan(root .. '/' .. src)
        end
    end
    scan(path)
    -- Project definitions take precedence over built-in headings.
    commands = vim.tbl_extend('keep', commands, headings)
    cache[buf] = commands
    return commands
end

function M:is_available()
    return filetypes[vim.bo.filetype] == true
end

function M:get_trigger_characters()
    return { '\\' }
end

function M:get_keyword_pattern()
    return [[\a\+]]
end

local function after_backslash(ctx)
    local slashes = ctx.cursor_before_line:match '(\\+)%a*$'
    return slashes and #slashes % 2 == 1
end

function M:complete(params, callback)
    local ctx = params.context
    if not after_backslash(ctx) then
        return callback {}
    end
    local items = {}
    local format = vim.lsp.protocol.InsertTextFormat
    local defining = ctx.cursor_before_line:match '\\%a*[Cc]ommand%*?%s*%{?%s*\\%a*$'
    local existing = defining or ctx.cursor_after_line:match '^%s*[%[{*]' or ctx.cursor_after_line:match '^%a'
    for name, fields_text in pairs(project_commands(ctx.bufnr)) do
        local suffix = existing and '' or fields_text
        items[#items + 1] = {
            label = name,
            word = name,
            kind = vim.lsp.protocol.CompletionItemKind.Function,
            insertText = name .. suffix .. (suffix ~= '' and '$0' or ''),
            insertTextFormat = suffix ~= '' and format.Snippet or format.PlainText,
            labelDetails = { detail = suffix:gsub('%$%d', '') },
        }
    end
    callback(items)
end

-- Hide bare duplicates from VimTeX, TexLab and LuaSnip. Keep references, citations,
-- actual server snippets and completions outside a TeX command intact.
function M.keep_entry(entry, ctx)
    if not M:is_available() or not after_backslash(ctx) then
        return true
    end
    local name = entry:get_insert_text():match '^\\?(%a+%*?)$'
    if not name or entry:get_completion_item().insertTextFormat == vim.lsp.protocol.InsertTextFormat.Snippet then
        return true
    end
    if entry.source.name == 'luasnip' then
        return not headings[name]
    end
    return not project_commands(ctx.bufnr)[name]
end

-- Rebuild lazily on the next command completion after a definition changes.
local group = vim.api.nvim_create_augroup('FrancisTexMacros', { clear = true })
vim.api.nvim_create_autocmd({ 'BufWritePost', 'FileChangedShellPost' }, {
    group = group,
    pattern = { '*.tex', '*.sty', '*.cls', '*.ltx', '*.md', '*.markdown' },
    callback = function()
        cache = {}
    end,
})
vim.api.nvim_create_autocmd('BufWipeout', {
    group = group,
    callback = function(event)
        cache[event.buf] = nil
    end,
})

return M
