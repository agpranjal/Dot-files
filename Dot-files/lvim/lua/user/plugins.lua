require("user.nvim-bufdel")

lvim.plugins = {
  { "sindrets/diffview.nvim", commit = "4516612fe98ff56ae0415a259ff6361a89419b0a", cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" }, opts = { use_icons = false } },
  { "nvim-treesitter/nvim-treesitter-context", commit = "31ec3ecf0e9b3b62d6e725e4aeba5c4d19699800", event = "BufReadPost", opts = { max_lines = 2, min_window_height = 18, on_attach = function(buf) return vim.bo[buf].filetype ~= "yaml" and vim.bo[buf].buftype == "" end } },
  { "towolf/vim-helm", commit = "2c8525fd98e57472769d137317bca83e477858ce", lazy = false },
  -- Ensure nvim-web-devicons loads early for proper icon rendering
  -- IMPORTANT: Make sure your terminal uses a Nerd Font (e.g., MesloLGS NF, FiraCode Nerd Font)
  -- for icons to display properly in status bar and number line
  {
    "nvim-tree/nvim-web-devicons",
    lazy = false, -- Load immediately
    config = function()
      require("nvim-web-devicons").setup({
        -- Enable default icons
        default = true,
        -- Enable strict mode for better icon matching
        strict = true,
        -- Enable color coding
        color_icons = true,
      })
    end,
  },
  { "chaoren/vim-wordmotion" },
  {
    "kevinhwang91/nvim-bqf",
    event = { "BufRead", "BufNew" },
    config = function()
      require("user.nvim-bqf")
    end
  },
  -- {
  --   "ggandor/leap.nvim",
  --   name = "leap",
  --   config = function()
  --     require("user.leap")
  --   end,
  -- },
  -- {
  --   "f-person/git-blame.nvim",
  --   event = "BufRead",
  --   config = function()
  --     require("user.git-blame")
  --   end,
  -- },
  {
    "karb94/neoscroll.nvim",
    event = "WinScrolled",
    config = function()
      require("user.neoscroll")
    end
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v2.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- This will use the already loaded instance
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("user.neo-tree")
    end
  },
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "javascriptreact", "typescriptreact", "vue", "svelte", "xml" },
    config = function()
      require("user.nvim-ts-autotag")
    end,
  },
  {
    "windwp/nvim-spectre",
    config = function()
      require("user.nvim-spectre")
    end,
  },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = "BufRead",
  },
  {
    "mrjones2014/nvim-ts-rainbow",
    config = function()
      require("user.nvim-ts-rainbow")
    end
  },
  {
    "norcalli/nvim-colorizer.lua",
    cond = function() return vim.o.termguicolors end,
    config = function()
      require("user.nvim-colorizer")
    end,
  },
  {
    "ahmedkhalf/lsp-rooter.nvim",
    event = "LspAttach",
    config = function()
      require("user.lsp-rooter")
    end,
  },
  {
    "ray-x/lsp_signature.nvim",
    event = "BufRead",
    config = function()
      require("user.lsp_signature")
    end,
  },
  {
    "ethanholz/nvim-lastplace",
    event = "BufRead",
    config = function()
      require("user.nvim-lastplace")
    end,
  },
  {
    "folke/todo-comments.nvim",
    event = "BufRead",
    config = function()
      require("user.todo-comments")
    end,
  },
  {
    "turbio/bracey.vim",
    cmd = { "Bracey", "BraceyStop", "BraceyReload", "BraceyEval" },
    build = "npm install --prefix server",
  },
  -- {
  --   "iamcco/markdown-preview.nvim",
  --   build = "cd app && npm install",
  --   ft = "markdown",
  --   config = function()
  --     require("user.markdown-preview")
  --   end,
  -- },
  {
    'gelguy/wilder.nvim',
    build = ":UpdateRemotePlugins",
    config = function()
      require("user.wilder").setup()
    end,
  },
  {
    "simrat39/symbols-outline.nvim",
    config = function()
      require("user.symbols-outline")
    end
  },
  {
    "Mofiqul/vscode.nvim",
    config = function()
      require("user.vscode")
    end
  },
  { "gpanders/editorconfig.nvim" },
  { "tomasr/molokai" },
  { "fmoralesc/molokayo" },
  { "AckslD/swenv.nvim" },
  {
    "stevearc/dressing.nvim",
    config = function()
      require("user.dressing")
    end
  },
  {
    "tzachar/cmp-tabnine",
    event = "InsertEnter",
    build = "./install.sh",
    dependencies = "hrsh7th/nvim-cmp",
    -- lazy = false,
    -- event = "BufRead"
    -- config = function()
    --   local tabnine = require "cmp_tabnine.config"
    --   tabnine:setup {
    --     max_lines = 1000,
    --     max_num_results = 10,
    --     sort = true,
    --   }
    -- end,
    -- opt = true,
  },
  {
    "rmagatti/goto-preview",
    dependencies = { "rmagatti/logger.nvim" },
    config = function()
      require("user.goto-preview")
    end
  },
  {
    "j-hui/fidget.nvim",
    branch = "legacy",
    event = "LspAttach",
    config = function()
      require("user.fidget")
    end
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    config = function()
      require("user.trouble")
    end
  },
  {
    "kylechui/nvim-surround",
    version = "*", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    config = function()
      require("user.nvim-surround")
    end
  },
  {
    "AckslD/nvim-neoclip.lua",
    dependencies = { 'kkharji/sqlite.lua', module = 'sqlite' },
    config = function()
      require('user.neoclip')
    end,
  },
  {
    "WhoIsSethDaniel/toggle-lsp-diagnostics.nvim",
    config = function()
      require("user.toggle-lsp-diagnostics")
    end
  },
  {
    "mbbill/undotree",
    config = function()
      require("user.undotree")
    end
  },
  {
    "rafi/awesome-vim-colorschemes"
  },
  {
    "sindrets/winshift.nvim",
    config = function()
      require("user.winshift")
    end
  },
  -- {
  --   "smoka7/multicursors.nvim",
  --   dependencies = {
  --     'smoka7/hydra.nvim',
  --   },
  --   config = function()
  --     require("user.multicursors")
  --   end
  -- },
  {
    "mg979/vim-visual-multi",
    config = function()
      -- Align is only defined in multi-cursor mode, after permanent mappings load.
      vim.cmd([[let g:VM_maps["Align"]                  = '\\A']])
    end,
  },
  {
    "chrisbra/csv.vim",
    ft = "csv",
    dependencies = { 'kkharji/sqlite.lua', module = 'sqlite' }
  },
  {
    "hashivim/vim-terraform",
    ft = { "terraform", "hcl", "tf" },
    config = function()
      -- Enable automatic formatting on save
      vim.g.terraform_fmt_on_save = 1
      -- Enable alignment
      vim.g.terraform_align = 1
    end,
  },
  {
    "hashicorp/hcl",
    ft = { "terraform", "hcl", "tf" },
  },
}
