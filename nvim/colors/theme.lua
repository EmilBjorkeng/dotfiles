vim.o.background = 'dark'
vim.cmd('highlight clear')
if vim.fn.exists('syntax_on') == 1 then
    vim.cmd('syntax reset')
end
vim.g.colors_name = 'theme' -- Must match the filename: colors/theme.lua

local function hi(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
end

-- ===== Palette =====
local c = {
    -- Base
    bg        = '#0c0c0c',
    fg        = '#d4d4d4',
    white     = '#ffffff',
    black     = '#000000',
    grey      = '#959595',  -- Noticeable against both fg and bg
    muted     = '#858585',  -- Line numbers, inactive UI
    darkgrey  = '#454545',  -- Subtle against bg

    -- Syntax
    comment   = '#3B8d68',
    string    = '#ce9178',
    number    = '#99ba81',
    keyword   = '#ab67b1',
    func      = '#f3dc77',
    types     = '#636fda',
    class     = '#4ec9b0',
    enum      = '#5468ff',
    parameter = '#82AFD2',
    operator  = '#A7ADE1',
    special   = '#d16969',  -- special chars (\n)
    delimiter = '#FFE15B',

    -- Status
    error     = '#ff2222',
    warning   = '#E0C097',
    hint      = '#9acbec',
    green     = '#068515',  -- Good things (diff add)
    red       = '#d32d33',  -- Bad, but not an error (diff delete)

    -- UI
    search    = '#ffff00',  -- Search matches and TODO
    subtlehl  = '#191520',  -- Cursor line and popups
    violet    = '#372e47',  -- Brighter subtlehl, selection and references
    greyblue  = '#394b70',  -- Changed text in diffs
    cyan      = '#7498a9',  -- Directories
}

-- ===== Base =====
hi('Normal',                { fg = c.fg, bg = c.bg })                   -- Normal text
hi('NormalFloat',           { fg = c.fg, bg = c.bg })                   -- Text in floating windows

-- ===== Syntax =====
hi('Comment',               { fg = c.comment, italic = true })          -- Comment (this)
hi('Constant',              { fg = c.types })                           -- NULL, EXIT_SUCCESS
hi('String',                { fg = c.string })                          -- "String"
hi('Character',             { fg = c.string })                          -- 'c', 'h'
hi('Number',                { fg = c.number })                          -- 1, 2, 3
hi('Boolean',               { fg = c.keyword })                         -- true, false
hi('Float',                 { fg = c.number })                          -- 2.7, 5.6

hi('Identifier',            { fg = c.types })                           -- this, let, </>
hi('Function',              { fg = c.func })                            -- Functions

hi('Statement',             { fg = c.keyword })                         -- local, return, do
hi('Conditional',           { fg = c.keyword })                         -- if, else
hi('Repeat',                { fg = c.keyword })                         -- for, while
hi('Label',                 { fg = c.func })                            -- ::label::, label:
hi('Operator',              { fg = c.operator })                        -- +, -, =
hi('Keyword',               { fg = c.keyword })                         -- async, import
hi('Exception',             { fg = c.keyword })                         -- try, catch

hi('PreProc',               { fg = c.keyword })                         -- #ifdef, #endif
hi('Include',               { fg = c.keyword })                         -- #include
hi('Define',                { fg = c.keyword })                         -- #define
hi('Macro',                 { fg = c.keyword })                         -- Same as Define

hi('Type',                  { fg = c.types })                           -- int, float, char
hi('StorageClass',          { fg = c.types })                           -- static, register
hi('Structure',             { fg = c.keyword })                         -- struct, union, enum
hi('Typedef',               { fg = c.types })                           -- typedef

hi('Special',               { fg = c.special })                         -- ${var}
hi('SpecialChar',           { fg = c.special })                         -- \n, \t
hi('Tag',                   { fg = c.types })                           -- Tags
hi('Delimiter',             { fg = c.delimiter })                       -- () {}
hi('SpecialComment',        { fg = c.comment })                         -- Special things in comments
hi('Debug',                 { fg = c.fg })                              -- Debugging statements
hi('Todo',                  { fg = c.bg, bg = c.search, bold = true })  -- TODO, FIXME

-- ===== Treesitter =====
-- Groups not listed here use the Syntax colours (@string uses String, etc.)
hi('@type.builtin',         { fg = c.types })                           -- Built-in types
hi('@function.builtin',     { fg = c.func })                            -- Built-in functions (print)
hi('@constant.builtin',     { fg = c.keyword })                         -- Built-in constants
hi('@variable',             { fg = c.fg })                              -- Regular variables
hi('@variable.builtin',     { fg = c.keyword })                         -- self, this
hi('@variable.parameter',   { fg = c.parameter })                       -- Function parameters
hi('@constructor',          { fg = c.class })                           -- Constructor calls
hi('@constructor.lua',      { fg = c.delimiter })                       -- {} tables in Lua

-- ===== LSP semantic tokens =====
-- Groups not listed here use the Treesitter colours
for _, kind in ipairs({
    'class', 'enum', 'interface', 'struct', 'type', 'typeParameter', 'namespace',
}) do
    hi('@lsp.type.' .. kind, { fg = c.class })
end

hi('@lsp.type.property',    { fg = c.fg })                              -- object.property, struct fields
hi('@lsp.type.enumMember',  { fg = c.enum })                            -- Enum.Value
hi('@lsp.type.decorator',   { fg = c.grey })                            -- @decorator
hi('@lsp.type.event',       { fg = c.special })                         -- UI events or similar

-- ===== Diagnostics =====
-- Virtual text and signs use the Diagnostic<Name> colours by default
for name, color in pairs({
    Error = c.error,
    Warn  = c.warning,
    Info  = c.types,
    Hint  = c.hint,
}) do
    hi('Diagnostic' .. name, { fg = color })
    hi('DiagnosticUnderline' .. name, { sp = color, undercurl = true })
end

-- ===== LSP UI =====
hi('LspInlayHint',          { fg = c.grey, italic = true })             -- Small inline type/name hints
hi('LspReferenceText',      { bg = c.violet })                          -- Reference to symbol (default)
hi('LspReferenceRead',      { bg = c.violet })                          -- Read reference
hi('LspReferenceWrite',     { bg = c.violet })                          -- Write reference
hi('LspCodeLens',           { fg = c.comment, italic = true })          -- Virtual text above functions
hi('LspCodeLensSeparator',  { fg = c.darkgrey })                        -- Separator between CodeLens items
hi('LspSignatureActiveParameter', { fg = c.search, bold = true })       -- Current param in call

-- ===== Editor UI =====
hi('LineNr',                { fg = c.muted })                           -- Line numbers (:set number)
hi('CursorLineNr',          { fg = c.white, bold = true })              -- Line number at the cursor
hi('SignColumn',            { fg = c.fg, bg = c.bg })                   -- Column next to the line number
hi('StatusLine',            { fg = c.black, bg = c.fg, bold = true })   -- Bar at the bottom
hi('StatusLineNC',          { fg = c.black, bg = c.muted })             -- Status line of inactive windows
hi('TabLine',               { fg = c.muted, bg = c.bg })                -- Inactive tabs (:set showtabline=2)
hi('TabLineSel',            { fg = c.white, bold = true })              -- Active tab
hi('TabLineFill',           { fg = c.fg, bg = c.bg })                   -- Rest of the tab line
hi('WinSeparator',          { fg = c.darkgrey })                        -- Line between windows

hi('Cursor',                { fg = c.bg, bg = c.fg })                   -- Character under the cursor
hi('CursorIM',              { fg = c.bg, bg = c.fg })                   -- Cursor in IME mode
hi('TermCursor',            { fg = c.bg, bg = c.fg })                   -- Cursor in :terminal
hi('CursorLine',            { bg = c.subtlehl })                        -- Cursor line (:set cursorline)
hi('CursorColumn',          { bg = c.subtlehl })                        -- Cursor column (:set cursorcolumn)
hi('ColorColumn',           { bg = c.subtlehl })                        -- Column marker (:set colorcolumn)
hi('QuickFixLine',          { bg = c.subtlehl })                        -- Current line in quickfix window

hi('Visual',                { bg = c.violet })                          -- Visual selection
hi('VisualNOS',             { bg = c.violet })                          -- Selection not owned by nvim
hi('MatchParen',            { bg = c.violet, bold = true })             -- The matching {} under the cursor
hi('Search',                { fg = c.black, bg = c.search })            -- Search matches (/search)
hi('IncSearch',             { fg = c.black, bg = c.search })            -- Match while typing
hi('CurSearch',             { fg = c.black, bg = c.search })            -- Match under the cursor
hi('Substitute',            { fg = c.black, bg = c.search })            -- :substitute replacement text

-- ===== Popups and floats =====
hi('Pmenu',                 { fg = c.fg, bg = c.subtlehl })             -- Popup menu
hi('PmenuSel',              { fg = c.fg, bg = c.darkgrey })             -- Selected item
hi('PmenuSbar',             { bg = c.darkgrey })                        -- Scroll bar background
hi('PmenuThumb',            { bg = c.white })                           -- Scroll bar handle
hi('FloatBorder',           { fg = c.grey, bg = c.bg })                 -- Floating window border
hi('FloatTitle',            { fg = c.func, bg = c.bg })                 -- Floating window title

-- ===== Messages =====
hi('ErrorMsg',              { fg = c.fg, bg = c.error })                -- Error message
hi('WarningMsg',            { fg = c.warning })                         -- Warning message
hi('MoreMsg',               { fg = c.types, bold = true })              -- The "-- More --" prompt
hi('ModeMsg',               { fg = c.fg, bold = true })                 -- Mode text: -- INSERT --

-- ===== Diff (nvim -d file1 file2) =====
hi('DiffAdd',               { fg = c.green })                           -- Added lines
hi('DiffChange',            { fg = c.grey })                            -- Changed lines
hi('DiffDelete',            { fg = c.red })                             -- Removed lines (dashed line)
hi('DiffText',              { bg = c.greyblue })                        -- Changed text in a changed line

-- ===== Spelling (:set spell) =====
hi('SpellBad',              { sp = c.error, undercurl = true })         -- Words spelt wrong
hi('SpellCap',              { sp = c.types, undercurl = true })         -- Should start with a capital
hi('SpellLocal',            { sp = c.keyword, undercurl = true })       -- Other region (color/colour)
hi('SpellRare',             { sp = c.number, undercurl = true })        -- Rare words

-- ===== Misc =====
hi('Folded',                { fg = c.fg, bg = c.darkgrey })             -- +-- Folded line
hi('FoldColumn',            { fg = c.grey, bg = c.bg })                 -- + Column of the fold
hi('Directory',             { fg = c.cyan })                            -- Directories (:Ex)
hi('Title',                 { fg = c.grey, bold = true })               -- Titles (top of :help)
hi('NonText',               { fg = c.darkgrey })                        -- Placeholder symbols
hi('EndOfBuffer',           { fg = c.darkgrey })                        -- ~ lines at end of buffer
hi('SpecialKey',            { fg = c.darkgrey })                        -- Unprintable characters
hi('Whitespace',            { fg = c.darkgrey })                        -- Whitespace (:set list)
hi('Conceal',               { fg = c.grey })                            -- Concealed text

-- ===== Plugin: rainbow-delimiters =====
hi('RainbowDelimiterYellow', { fg = c.delimiter })
hi('RainbowDelimiterViolet', { fg = '#DA70D6' })
hi('RainbowDelimiterRed',    { fg = '#E06C75' })
hi('RainbowDelimiterBlue',   { fg = '#61AFEF' })
hi('RainbowDelimiterGreen',  { fg = '#3CB371' })
hi('RainbowDelimiterOrange', { fg = '#FF7F50' })
hi('RainbowDelimiterCyan',   { fg = '#56B6C2' })
