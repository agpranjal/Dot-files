-- Keep ANSI colours linked to the current terminal profile.
vim.o.termguicolors = false
vim.cmd("highlight clear")
vim.g.colors_name = "terminalink"
local function paint(groups, fg, attrs)
  for g in groups:gmatch("%S+") do
    local opts = vim.tbl_extend("force", {}, attrs or {})
    opts.ctermfg = fg
    vim.api.nvim_set_hl(0, g, opts)
  end
end
paint("Normal NormalNC NormalFloat SignColumn EndOfBuffer NeoTreeNormal NeoTreeNormalNC StatusLine StatusLineNC WinBar WinBarNC TabLineFill BufferLineFill")
paint("Comment",8,{italic=true})
paint("LineNr NonText Whitespace SpecialKey FoldColumn WinSeparator FloatBorder TelescopeBorder NeoTreeDimText NeoTreeIndentMarker IndentBlanklineChar IblIndent GitSignsCurrentLineBlame BufferLineBackground BufferLineSeparator TabLine",8)
paint("CursorLine TreeSitterContext Folded",nil,{ctermbg=0})
paint("CursorLineNr Directory Title NeoTreeRootName TelescopeTitle TelescopePromptPrefix",4,{bold=true})
paint("BufferLineBufferSelected BufferLineIndicatorSelected TabLineSel",4,{bold=true,underline=true})
paint("Function @function @function.call @function.method @tag @property @field GitSignsChange IndentBlanklineContextChar",4)
paint("Identifier @variable",nil)
paint("Keyword Statement Conditional Repeat Include PreProc @keyword @keyword.return @keyword.function",5,{bold=true})
paint("String Character @string GitSignsAdd DiagnosticOk",2)
paint("Number Float Boolean Constant @number @boolean @constant Special",3)
paint("Type StorageClass Operator @type @variable.parameter @attribute @tag.attribute @constructor DiagnosticInfo DiagnosticHint",6)
paint("Error ErrorMsg DiagnosticError GitSignsDelete",1,{bold=true})
paint("WarningMsg DiagnosticWarn",3)
paint("Visual PmenuSel TelescopeSelection NeoTreeCursorLine",4,{reverse=true,bold=true})
paint("Pmenu",nil,{ctermbg=0})
paint("Search CurSearch IncSearch",3,{reverse=true})
paint("MatchParen",6,{bold=true,underline=true})
paint("DiffAdd",2,{reverse=true})
paint("DiffDelete",1,{reverse=true})
paint("DiffChange",6)
paint("DiffText",6,{reverse=true})
