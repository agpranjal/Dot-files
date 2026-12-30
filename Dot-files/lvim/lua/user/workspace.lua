local api = vim.api
local group = api.nvim_create_augroup("TerminalWorkspace", { clear = true })
local function on(events, opts)
  opts.group = group
  api.nvim_create_autocmd(events, opts)
end

-- Use the native statusline so third-party themes cannot freeze the RGB palette.
lvim.builtin.lualine.active = false
lvim.builtin.breadcrumbs.active = false
vim.opt.laststatus = 3
vim.opt.showmode = false
vim.opt.showtabline = 2
local function badges()
  for name, color in pairs({Normal=4, Insert=2, Visual=5, Replace=1, Command=3, Term=6}) do
    api.nvim_set_hl(0, "Mode"..name, {ctermfg=color, reverse=true, bold=true})
  end
end
badges()
on("ColorScheme", {callback=badges})
local modes={n="Normal",i="Insert",v="Visual",V="Visual",["\22"]="Visual",R="Replace",c="Command",t="Term"}
local function escape(s) return (s:gsub("%%","%%%%")) end
function _G.TerminalWorkspaceLine()
  local m=modes[vim.fn.mode():sub(1,1)] or "Normal"
  local git=vim.b.gitsigns_status_dict or {}
  local parts={"%#Mode"..m.."# "..m:upper().." %*"}
  if git.head and git.head~="" then table.insert(parts," %#Statement#"..escape(git.head).."%*") end
  for _,item in ipairs({{"added","GitSignsAdd","+"},{"changed","GitSignsChange","~"},{"removed","GitSignsDelete","-"}}) do
    local n=git[item[1]] or 0
    if n>0 then table.insert(parts," %#"..item[2].."#"..item[3]..n.."%*") end
  end
  local d=vim.diagnostic.count(0)
  table.insert(parts,"   %<%t%m%r%=")
  if d[1] then table.insert(parts,"%#DiagnosticError# E"..d[1].."%*") end
  if d[2] then table.insert(parts,"%#DiagnosticWarn# W"..d[2].."%*") end
  return table.concat(parts).."  %#Type#%y%*   %l:%c   %p%% "
end
vim.o.statusline="%!v:lua.TerminalWorkspaceLine()"
local t=lvim.builtin.telescope
t.theme="center"
t.defaults.prompt_prefix="Find  "
t.defaults.selection_caret="> "
t.defaults.layout_strategy="horizontal"
t.defaults.layout_config={width=0.88,height=0.8,horizontal={preview_width=0.53,preview_cutoff=105}}
t.defaults.sorting_strategy="ascending"
t.defaults.layout_config.horizontal.prompt_position="top"
t.defaults.file_ignore_patterns={"node_modules/","%.terraform/","__pycache__/","%.git/"}
local line=lvim.builtin.bufferline.options
line.separator_style="thin"
line.show_close_icon=false
line.show_buffer_close_icons=false
line.show_buffer_icons=false
line.diagnostics=false
lvim.builtin.indentlines.options.char="│"
lvim.builtin.indentlines.options.context_char="│"
local git=lvim.builtin.which_key.mappings.g
git.B={"<cmd>Gitsigns toggle_current_line_blame<cr>","Toggle inline blame"}
git.D={"<cmd>DiffviewOpen<cr>","Review changes"}
git.H={"<cmd>DiffviewFileHistory %<cr>","File history"}
git.X={"<cmd>DiffviewClose<cr>","Close review"}
on("VimEnter",{callback=function()
  vim.schedule(function()
    vim.diagnostic.config({severity_sort=true,virtual_text={spacing=2,prefix="",severity={min=vim.diagnostic.severity.WARN}},float={border="rounded",source="if_many"}})
  end)
end})
require("user.infrastructure")
