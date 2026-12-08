vim.opt.number = true
vim.opt.termguicolors = true
vim.g.mapleader = " "
vim.g.maplocalleader = " "
local is_win = vim.fn.has("win32") == 1
-- Copy selections to the system clipboard.
vim.keymap.set("x", "<C-c>", '"+y', { silent = true, desc = "Copy selection to system clipboard" })
if is_win and vim.fn.argc() == 0 and vim.fn.isdirectory("C:/Users/pretb/code") == 1 then
    vim.api.nvim_set_current_dir("C:/Users/pretb/code")
end
if vim.g.neovide then
    vim.g.neovide_cursor_vfx_mode = "railgun"
    vim.o.guifont = "0xProto Nerd Font Mono:h12"
end
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.opt.tabstop = 4
    vim.opt.shiftwidth = 4
    vim.opt.expandtab = true
    vim.notify("lazy.nvim bootstrap failed. Check GitHub connectivity, then restart Neovim.", vim.log.levels.WARN)
    return
  end
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup({
  {
    "github/copilot.vim",
    event = "InsertEnter",
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {}
  },
  {
    "sphamba/smear-cursor.nvim",
    event = "VimEnter",
    cond = not vim.g.neovide,
    opts = {
      smear_between_buffers = true,
      smear_between_neighbor_lines = true,
      scroll_buffer_space = true,
      legacy_computing_symbols_support = false,
      }
  },

   {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        transparent = true,
        styles = {
          sidebars = "transparent",
          floats = "transparent",
        },
      })

      local function apply_transparency()
        local groups = {
          "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer",
          "MsgArea", "TelescopeNormal", "TelescopeBorder", "NvimTreeNormal",
          "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeSignColumn", "NeoTreeWinSeparator",
          "NeoTreeEndOfBuffer", "NeoTreeFloatNormal", "NeoTreeFloatBorder",
          "TabLine", "TabLineFill", "TabLineSel", "StatusLine", "StatusLineNC",
          "WinBar", "WinBarNC"
        }
        for _, group in ipairs(groups) do
          vim.api.nvim_set_hl(0, group, { bg = "NONE", ctermbg = "NONE" })
        end

        for hl, _ in pairs(vim.api.nvim_get_hl(0, {})) do
          if hl:find("^BufferLine") or hl:find("^TabLine") then
            vim.api.nvim_set_hl(0, hl, { bg = "NONE", ctermbg = "NONE" })
          end
        end

        vim.api.nvim_set_hl(0, "NeoTreeGitIgnored", { fg = "#565f89", ctermfg = "Grey", italic = true })
        vim.api.nvim_set_hl(0, "NeoTreeDimText", { fg = "#565f89", ctermfg = "Grey" })
      end

      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "*",
        callback = function()
          apply_transparency()
          -- Reapply highlights after plugins load.
          vim.defer_fn(apply_transparency, 100)
        end
      })

      vim.cmd([[colorscheme tokyonight-night]])
      apply_transparency()
      vim.defer_fn(apply_transparency, 500)
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local languages = { "c", "cpp", "go", "lua", "vim", "vimdoc",
                          "python", "javascript", "html", "css", "typescript", "tsx",
                          "markdown", "markdown_inline" }
      require("nvim-treesitter").setup({})
      if vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install(languages)
      else
        vim.notify("Install tree-sitter-cli >= 0.26.1, then run :TSInstall all or select languages.", vim.log.levels.WARN)
      end
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp", "go", "lua", "vim", "help", "python",
                    "javascript", "javascriptreact", "html", "css", "typescript", "typescriptreact",
                    "markdown" },
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
   },
   {
     "lewis6991/gitsigns.nvim",
     event = { "BufReadPre", "BufNewFile" },
     opts = {
       signs = {
         add          = { text = '│' },
         change       = { text = '│' },
         delete       = { text = '_' },
         topdelete    = { text = '‾' },
         changedelete = { text = '~' },
       },
     }
   },
   {
     "nvim-telescope/telescope.nvim",
     branch = "0.1.x",
     dependencies = { "nvim-lua/plenary.nvim" }
   },
   {
     "akinsho/bufferline.nvim",
     version = "*",
     dependencies = "nvim-tree/nvim-web-devicons",
     opts = {
       options = {
         mode = "buffers",
         separator_style = "thin",
         show_buffer_close_icons = true,
         show_close_icon = true,
         offsets = {
           {
             filetype = "neo-tree",
             text = "File Explorer",
             text_align = "center",
             separator = true,
           }
         },
       },
       highlights = {
         fill = { bg = "NONE" },
         background = { bg = "NONE" },
         tab = { bg = "NONE" },
         tab_selected = { bg = "NONE" },
         buffer_visible = { bg = "NONE" },
         buffer_selected = { bg = "NONE", italic = false },
         indicator_visible = { bg = "NONE" },
         indicator_selected = { bg = "NONE" },
         modified = { bg = "NONE" },
         modified_visible = { bg = "NONE" },
         modified_selected = { bg = "NONE" },
         close_button = { bg = "NONE" },
         close_button_visible = { bg = "NONE" },
         close_button_selected = { bg = "NONE" },
         duplicate_selected = { bg = "NONE" },
         duplicate_visible = { bg = "NONE" },
         duplicate = { bg = "NONE" },
         pick_selected = { bg = "NONE" },
         pick_visible = { bg = "NONE" },
         pick = { bg = "NONE" },
         offset_separator = { bg = "NONE" },
       },
     }
   },
   {
     "nvim-lualine/lualine.nvim",
     dependencies = { "nvim-tree/nvim-web-devicons" },
     opts = {
       options = {
         theme = "tokyonight",
         component_separators = "|",
         section_separators = { left = "", right = "" },
       }
     }
   },
    {
      "neovim/nvim-lspconfig",
      dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
      },
      config = function()
        require("mason").setup()
        require("mason-lspconfig").setup({
          ensure_installed = { "lua_ls", "pyright", "ts_ls", "clangd" },
        })

        vim.api.nvim_create_autocmd("LspAttach", {
          callback = function(args)
            local bufnr = args.buf
            local opts = { buffer = bufnr, silent = true }
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
            vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
            vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          end,
        })

        vim.lsp.enable("lua_ls")
        vim.lsp.enable("pyright")
        vim.lsp.enable("ts_ls")

        local clangd_cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
        }
        if is_win then
          table.insert(clangd_cmd, "--query-driver=C:/msys64/ucrt64/bin/g++,C:/msys64/ucrt64/bin/c++,C:/msys64/ucrt64/bin/*")
        end
        vim.lsp.config("clangd", {
          cmd = clangd_cmd,
        })
        vim.lsp.enable("clangd")
      end
    },
    {
      "brianhuster/live-preview.nvim",
      dependencies = {
        "nvim-telescope/telescope.nvim",
      },
      cmd = { "LivePreview" },
    },
    {
      'vyfor/cord.nvim',
      event = 'VeryLazy',
      opts = {},
    },
    {
      "nvim-neo-tree/neo-tree.nvim",
      branch = "v3.x",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
      },
      keys = {
        { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "NeoTree toggle" },
      },
      config = function()
        require("neo-tree").setup({
          close_if_last_window = true,
          window = {
            width = 30,
            mappings = {
              ["<space>"] = "none",
            },
          },
          filesystem = {
            filtered_items = {
              visible = true,
              hide_dotfiles = false,
              hide_gitignored = false,
            },
            follow_current_file = {
              enabled = true,
            },
            use_libuv_file_watcher = true,
          },
        })
      end,
    },
    {
      "goolord/alpha-nvim",
      dependencies = { "nvim-tree/nvim-web-devicons" },
      config = function()
        local alpha = require("alpha")
        local dashboard = require("alpha.themes.dashboard")
        vim.api.nvim_set_hl(0, "SharinganRed", { fg = "#ff2a2a", bold = true })
        vim.api.nvim_set_hl(0, "SharinganWhite", { fg = "#e6e6e6" })
        vim.api.nvim_set_hl(0, "SharinganBlue", { fg = "#3d59a1", bold = true })
        vim.api.nvim_set_hl(0, "SharinganBlack", { fg = "#1a1a1a", bold = true })

        dashboard.section.header.val = {
          "⠤⣤⣤⣤⣄⣀⣀⣀⣀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⣠⣤⠤⠤⠴⠶⠶⠶⠶",
          "⢠⣤⣤⡄⣤⣤⣤⠄⣀⠉⣉⣙⠒⠤⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⠴⠘⣉⢡⣤⡤⠐⣶⡆⢶⠀⣶⣶⡦",
          "⣄⢻⣿⣧⠻⠇⠋⠀⠋⠀⢘⣿⢳⣦⣌⠳⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠞⣡⣴⣧⠻⣄⢸⣿⣿⡟⢁⡻⣸⣿⡿⠁",
          "⠈⠃⠙⢿⣧⣙⠶⣿⣿⡷⢘⣡⣿⣿⣿⣷⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⣾⣿⣿⣿⣷⣝⡳⠶⠶⠾⣛⣵⡿⠋⠀⠀",
          "⠀⠀⠀⠀⠉⠻⣿⣶⠂⠘⠛⠛⠛⢛⡛⠋⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠉⠛⠀⠉⠒⠛⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⣿⡇⠀⠀⠀⠀⠀⢸⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⣿⡇⠀⠀⠀⠀⠀⣾⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⣿⡇⠀⠀⠀⠀⠀⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⢻⡁⠀⠀⠀⠀⠀⢸⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⠘⡇⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀⠀⠀⠀⠀⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
          "⠀⠀⠀ ⠀⠀⠀⠿",
        }

        dashboard.section.header.opts.hl = {
          { { "SharinganWhite", 0, 30 }, { "SharinganWhite", 117, 150 } },
          { { "SharinganWhite", 0, 45 }, { "SharinganWhite", 105, 150 } },
          { { "SharinganWhite", 0, 51 }, { "SharinganWhite", 102, 150 } },
          { { "SharinganWhite", 0, 51 }, { "SharinganWhite", 99, 144 } },
          {
            { "SharinganWhite", 12, 18 },
            { "SharinganRed",   18, 24 },
            { "SharinganWhite", 24, 51 },
            { "SharinganWhite", 111, 135 },
          },
          { { "SharinganRed", 18, 24 }, { "SharinganRed", 39, 45 } },
          { { "SharinganRed", 18, 24 }, { "SharinganRed", 39, 42 } },
          { { "SharinganRed", 18, 24 }, { "SharinganRed", 39, 42 } },
          { { "SharinganRed", 18, 24 }, { "SharinganRed", 39, 42 } },
          { { "SharinganRed", 18, 24 } },
          { { "SharinganRed", 21, 24 } },
          { { "SharinganRed", 19, 22 } },
        }

        dashboard.section.buttons.val = {
          dashboard.button("n", "  New file", ":ene <BAR> startinsert <CR>"),
          dashboard.button("f", "  Find file", ":Telescope find_files<CR>"),
          dashboard.button("r", "  Recent files", ":Telescope oldfiles<CR>"),
          dashboard.button("c", "  Config", ":e " .. vim.fn.fnameescape(vim.fn.stdpath("config") .. "/init.lua") .. "<CR>"),
          dashboard.button("q", "  Quit", ":qa<CR>"),
        }

        local handle = io.popen("nvim --version")
        local version = "Neovim"
        if handle then
          local result = handle:read("*a")
          handle:close()
          version = result:match("NVIM v([^\n]+)") or "Neovim"
        end

        dashboard.section.footer.val = {
          "start building"
        }

        local terminal_height = vim.o.lines
        local dashboard_height = 22
        local top_padding = math.max(1, math.floor((terminal_height - dashboard_height) / 2))

        dashboard.config.layout = {
          { type = "padding", val = top_padding },
          dashboard.section.header,
          { type = "padding", val = 2 },
          dashboard.section.buttons,
          { type = "padding", val = 2 },
          dashboard.section.footer,
        }

        alpha.setup(dashboard.opts)
      end
    },
})
vim.opt.guicursor = "i:block-blinkwait700-blinkon400-blinkoff400"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.api.nvim_create_autocmd("FileType", {
  pattern = "alpha",
  callback = function()
    vim.opt_local.list = false
    vim.opt_local.fillchars = { eob = " " }
    vim.opt_local.foldenable = false
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false

    pcall(function()
      vim.b.miniindentscope_disable = true
      vim.b.indent_blankline_enabled = false
      vim.b.ibl_line_active = false
    end)

    -- Keep dashboard navigation on its buttons.
    local nops = {
      "<ScrollWheelDown>", "<ScrollWheelUp>",
      "<C-d>", "<C-u>", "<C-f>", "<C-b>",
      "G", "<PageDown>", "<PageUp>",
      "H", "M", "L",
    }
    for _, key in ipairs(nops) do
      vim.keymap.set("n", key, "<Nop>", { buffer = true, silent = true })
    end

    vim.keymap.set("n", "<Down>", "j", { buffer = true, silent = true, remap = true })
    vim.keymap.set("n", "<Up>", "k", { buffer = true, silent = true, remap = true })
  end,
})

vim.cmd([[cnoreabbrev <expr> now (getcmdtype() == ':' && getcmdline() == 'cd now') ? '%:p:h' : 'now']])

local md_preview_active = false
vim.api.nvim_create_user_command("Md", function(opts)
  local arg = opts.args == "" and "toggle" or opts.args
  if arg == "toggle" then
    if md_preview_active then
      vim.cmd("LivePreview close")
      md_preview_active = false
    else
      vim.cmd("LivePreview start")
      md_preview_active = true
    end
  elseif arg == "close" or arg == "stop" or arg == "untoggle" then
    vim.cmd("LivePreview close")
    md_preview_active = false
  elseif arg == "start" or arg == "pick" then
    vim.cmd("LivePreview " .. arg)
    md_preview_active = true
  else
    vim.cmd("LivePreview " .. arg)
  end
end, {
  nargs = "?",
  complete = function(arg_lead)
    local subcmds = { "toggle", "start", "close", "stop", "untoggle", "pick" }
    return vim.tbl_filter(function(cmd)
      return vim.startswith(cmd, arg_lead)
    end, subcmds)
  end,
  desc = "Shortcut for LivePreview commands",
})
vim.cmd([[cnoreabbrev <expr> md (getcmdtype() == ':' && getcmdline() == 'md') ? 'Md' : 'md']])
