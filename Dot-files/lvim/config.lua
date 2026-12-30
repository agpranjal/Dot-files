require("user.treesitter-compat") -- must run before nvim-treesitter loads
require("user.options")
require("user.keys")
require("user.mappings")
require("user.autocmd")
require("user.indentlines")
require("user.lsp")
require("user.none-ls-compat")
require("user.python-venv")
require("user.terraform")

require("user.plugins")

lvim.colorscheme = "terminalink"

lvim.builtin.illuminate.active = false
lvim.builtin.autopairs.map_bs = false -- shows conflict warning
lvim.builtin.nvimtree.active = false  -- NOTE: using neo-tree
lvim.builtin.bufferline.options.always_show_bufferline = true
lvim.builtin.bufferline.options.offsets = {
  { filetype = "neo-tree", text = "Explorer", highlight = "Directory", text_align = "center" },
}
lvim.builtin.bufferline.options.indicator.style = "underline"
lvim.builtin.bufferline.options.themable = true
-- Ensure icons are enabled in bufferline
lvim.builtin.bufferline.options.show_buffer_icons = false
lvim.builtin.bufferline.options.show_buffer_close_icons = false
lvim.builtin.bufferline.options.show_close_icon = false
-- lvim.builtin.bufferline.options.separator_style = "slant" | "slope" | "thick" | "thin" | { 'any', 'any' },

vim.cmd([[
  " Use the system Python with pynvim installed.
  let g:python3_host_prog="/usr/bin/python3"
  
  " Disable unused providers to avoid health check warnings
  let g:loaded_perl_provider = 0
  let g:loaded_ruby_provider = 0
]])

-- Use :W to write, :Wq to write and quit
vim.api.nvim_create_user_command("W", "w", { nargs = 0 })
vim.api.nvim_create_user_command("Wq", "wq", { nargs = 0 })

lvim.builtin.dap.active = false
lvim.builtin.which_key.mappings.d = {
  name = "Diagnostics",
  t = { "<cmd>Trouble<cr>", "trouble" },
  w = { "<cmd>Trouble diagnostics toggle<cr>", "Workspace Diagnostics" },
  d = { "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", "Document Diagnostics" },
  q = { "<cmd>Trouble quickfix<cr>", "quickfix" },
  l = { "<cmd>Trouble loclist<cr>", "loclist" },
  r = { "<cmd>Trouble lsp_references<cr>", "Current Word References" },
}

lvim.builtin.gitsigns.opts.current_line_blame = true
lvim.builtin.gitsigns.opts.current_line_blame_formatter = '     <author> • <author_time:%R>'
lvim.builtin.gitsigns.opts.current_line_blame_opts = {
  virt_text = true,
  virt_text_pos = 'eol', -- 'eol' | 'overlay' | 'right_align'
  delay = 750,
  ignore_whitespace = false,
  virt_text_priority = 30,
}

-- Disable ruff lsp for python
vim.list_extend(lvim.lsp.automatic_configuration.skipped_servers, { "ruff" })
-- Comment.nvim calculates context when invoked. Avoid legacy idle handlers on parserless files.
vim.g.loaded_ts_context_commentstring = 1
local original_comment = lvim.builtin.comment.pre_hook
lvim.builtin.comment.pre_hook = function(...)
  if vim.treesitter.get_parser(0, nil, {error=false}) then return original_comment(...) end
end
require("user.workspace")
