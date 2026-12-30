lvim.builtin.nvimtree.active = false -- NOTE: using neo-tree

-- Ensure nvim-web-devicons is loaded before neo-tree
-- This is critical for icons to display properly in neo-tree
local ok, devicons = pcall(require, "nvim-web-devicons")
if ok then
  devicons.setup({
    default = true,
    strict = true,
    color_icons = true,
  })
else
  vim.notify("nvim-web-devicons not found! Icons may not display properly.", vim.log.levels.WARN)
end

require "neo-tree".setup {
  renderers = {
    directory = { { "indent", with_expanders = true, expander_collapsed = "›", expander_expanded = "⌄" }, { "name" }, { "git_status" } },
    file = { { "indent" }, { "name" }, { "git_status" }, { "diagnostics" } },
  },
  close_if_last_window = true,
  open_files_do_not_replace_types = { "terminal", "trouble", "qf", "spectre" },
  default_component_configs = {
    indent = {
      indent_size = 2,
    },
    -- Icons are automatically handled by nvim-web-devicons
    -- No need to override unless you want custom icons
    name = {
      trailing_slash = false,
      use_git_status_colors = true,
      highlight = "NeoTreeFileName"
    },
    git_status = {
      symbols = {
        -- Using simpler Unicode characters that work with most fonts
        added     = "✚",
        modified  = "●",
        deleted   = "✖",
        renamed   = "➜",
        untracked = "?",
        ignored   = "◌",
        unstaged  = "○",
        staged    = "●",
        conflict  = "⚠",
      }
    },
  },
  window = {
    width = 32,
    mappings = {
      ["<space>"] = "none"
    }
  },
  filesystem = {
    hijack_netrw_behavior = "disabled",
    filtered_items = {
      visible = false,
      hide_by_name = { ".git", "node_modules", ".terraform", "__pycache__", ".venv" },
      hide_dotfiles = false,
      hide_gitignored = true,
      hide_hidden = false,
    },
    follow_current_file = true,
    use_libuv_file_watcher = true,
  },
  buffers = {
    follow_current_file = true,
    group_empty_dirs = true
  }
}

function _custom_neotree_toggle()
  vim.cmd [[
    UndotreeHide
    Neotree reveal_force_cwd show toggle
  ]]
end

lvim.builtin.which_key.mappings["e"] = {
  _custom_neotree_toggle,
  "Explorer"
}

vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("NeoTreeOpenOnStartup", { clear = true }),
  callback = function()
    if vim.fn.isdirectory(vim.fn.expand("%:p")) == 1 and #vim.api.nvim_list_uis() > 0 then vim.cmd("Neotree current") return end
    if #vim.api.nvim_list_uis() > 0 and vim.o.columns >= 105 and vim.bo.buftype == "" and vim.fn.argc() > 0 then
      vim.cmd("Neotree reveal_force_cwd show")
    end
  end,
})
