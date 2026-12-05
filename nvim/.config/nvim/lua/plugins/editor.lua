-- Aerial
-- Comment
-- Copilot Chat
-- Early Retirement
-- Todo Comments
-- GitSigns
-- Harpoon2
-- Leap
-- mini.bufremove
-- mini.pairs
-- Mkdir
-- Neoclip
-- Neoscroll
-- Telescope
-- Vim Illuminate
-- Vim Sleuth
-- Vim Tmux Navigator
-- WhichKey

local buho_navigator = (vim.env.PROJECTS or '') .. '/buho/main/editors/vim-buho-navigator'

return {
  { -- "gc" to comment visual regions/lines
    'numToStr/Comment.nvim',
    opts = {},
  },

  -- {
  --   'CopilotC-Nvim/CopilotChat.nvim',
  --   dependencies = {
  --     { 'nvim-lua/plenary.nvim', branch = 'master' },
  --   },
  --   build = 'make tiktoken',
  --   opts = {
  --     -- See Configuration section for options
  --   },
  --   config = function()
  --     vim.keymap.set('n', '<leader>co', '<cmd>CopilotChatToggle<cr>', { desc = 'Open Copilot Chat' })
  --   end,
  -- },

  {
    'hat0uma/csvview.nvim',
    opts = {
      keymaps = {
        -- Text objects for selecting fields
        textobject_field_inner = { 'if', mode = { 'o', 'x' } },
        textobject_field_outer = { 'af', mode = { 'o', 'x' } },
        -- Excel-like navigation:
        -- Use <Tab> and <S-Tab> to move horizontally between fields.
        -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
        -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
        jump_next_field_end = { '<Tab>', mode = { 'n', 'v' } },
        jump_prev_field_end = { '<S-Tab>', mode = { 'n', 'v' } },
        jump_next_row = { '<Enter>', mode = { 'n', 'v' } },
        jump_prev_row = { '<S-Enter>', mode = { 'n', 'v' } },
      },
      parser = { comments = { '#', '//' } },
      view = { display_mode = 'border' },
    },
    cmd = { 'CsvViewEnable', 'CsvViewDisable', 'CsvViewToggle' },
    keys = {
      { '<leader>uc', '<cmd>CsvViewToggle<CR>', desc = 'Toggle CSV view' },
    },
  },

  -- {
  --   'chrisgrieser/nvim-early-retirement',
  --   config = function()
  --     require('early-retirement').setup {
  --       deleteBufferWhenFileDeleted = true,
  --       ignoreAltFile = true,
  --       ignoreUnsavedChangesBufs = true,
  --       ignoreVisibleBufs = true,
  --       minimumBufferNum = 5,
  --       retirementAgeMins = 20,
  --     }
  --   end,
  --   event = 'VeryLazy',
  -- },

  { -- Highlight todo, notes, etc in comments
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {
      keywords = {
        TODO = { icon = '', color = 'info' },
      },
      highlight = {
        after = '',
        pattern = [[.*<((KEYWORDS)%(\(.{-1,}\))?):]],
      },
      search = {
        pattern = [[\b(KEYWORDS)(\(\w*\))*:]],
      },
    },
  },

  { -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '-' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      preview_config = {
        border = GlobalConfig.border,
        style = 'minimal',
        relative = 'cursor',
        row = 0,
        col = 1,
      },
      on_attach = function(buffer)
        local gs = package.loaded.gitsigns

        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buffer, desc = desc })
        end

        map('n', ']c', gs.next_hunk, 'Next change')
        map('n', '[c', gs.prev_hunk, 'Prev change')

        map({ 'n', 'v' }, '<leader>ghs', ':Gitsigns stage_hunk<CR>', 'Stage hunk')
        map({ 'n', 'v' }, '<leader>ghr', ':Gitsigns reset_hunk<CR>', 'Reset hunk')
        map('n', '<leader>ghS', gs.undo_stage_hunk, 'Undo stage hunk')

        map('n', '<leader>ghf', gs.stage_buffer, 'Stage file')
        map('n', '<leader>ghR', gs.reset_buffer, 'Reset file')

        map('n', '<leader>ghp', gs.preview_hunk_inline, 'Preview hunk inline')

        map('n', '<leader>gbl', function()
          gs.blame_line { full = true }
        end, 'Blame line')
        map('n', '<leader>gbb', '<cmd>Gitsigns blame<CR>', 'Blame buffer')
        map('n', '<leader>gbt', '<cmd>Gitsigns toggle_current_line_blame<CR>', 'Toggle line blame')

        map('n', '<leader>gdl', gs.diffthis, 'Diff this')
        map('n', '<leader>gdp', function()
          gs.diffthis '~'
        end, 'Diff this ~')

        map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', 'Hunk')
        map({ 'o', 'x' }, 'ah', ':<C-U>Gitsigns select_hunk<CR>', 'Hunk')
      end,
    },
  },

  { -- Open the current file, line or selection on the git remote
    'linrongbin16/gitlinker.nvim',
    cmd = 'GitLink',
    keys = {
      -- rev=HEAD skips the search for the closest pushed commit: the url carries the
      -- branch name, so the rev is only used to check the file exists and is unchanged.
      { '<leader>goo', '<cmd>GitLink! file rev=HEAD<cr>', desc = 'Open file' },
      { '<leader>gol', '<cmd>GitLink! current_branch rev=HEAD<cr>', mode = { 'n', 'v' }, desc = 'Open line' },
      { '<leader>goy', '<cmd>GitLink current_branch rev=HEAD<cr>', mode = { 'n', 'v' }, desc = 'Yank link' },
      { '<leader>gor', '<cmd>GitLink! repo rev=HEAD<cr>', desc = 'Open repo' },
    },
    opts = {
      message = false,
      router = {
        file = {
          ['^github%.com'] = 'https://github.com/{_A.ORG}/{_A.REPO}/blob/{_A.CURRENT_BRANCH}/{_A.FILE}',
        },
        repo = {
          ['^github%.com'] = 'https://github.com/{_A.ORG}/{_A.REPO}',
        },
      },
    },
  },

  { -- Easily navigate between working files
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    event = 'VeryLazy',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      local harpoon = require 'harpoon'
      harpoon.setup {
        settings = {
          save_on_toggle = true,
          save_on_change = true,
        },
      }

      vim.keymap.set('n', '<leader>ma', function()
        harpoon:list():add()
      end, { desc = 'Add current file to harpoon' })

      vim.keymap.set('n', '<leader>mo', function()
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end, { desc = 'Open harpoon menu' })

      vim.keymap.set('n', '<M-q>', function()
        harpoon:list():select(1)
      end)

      vim.keymap.set('n', '<M-w>', function()
        harpoon:list():select(2)
      end)

      vim.keymap.set('n', '<M-e>', function()
        harpoon:list():select(3)
      end)

      vim.keymap.set('n', '<M-d>', function()
        harpoon:list():select(4)
      end)
    end,
  },

  {
    url = 'https://codeberg.org/andyg/leap.nvim',
    config = function()
      local leap = require 'leap'

      leap.opts.special_keys.prev_target = '<backspace>'
      leap.opts.special_keys.prev_group = '<backspace>'
      leap.opts.safe_labels = {}

      vim.keymap.set({ 'n', 'x', 'o' }, 'm', '<Plug>(leap-forward)', { desc = 'Leap forward' })
      vim.keymap.set({ 'n', 'x', 'o' }, 'M', '<Plug>(leap-backward)', { desc = 'Leap backward' })
      vim.keymap.set({ 'n', 'x', 'o' }, 'gm', '<Plug>(leap-from-window)', { desc = 'Leap from window' })

      -- LeapLeave also fires on cancel, so only flash when the cursor moved.
      local origin
      vim.api.nvim_create_autocmd('User', {
        pattern = 'LeapEnter',
        callback = function()
          origin = { vim.api.nvim_get_current_win(), vim.api.nvim_win_get_cursor(0) }
        end,
      })
      vim.api.nvim_create_autocmd('User', {
        pattern = 'LeapLeave',
        callback = function()
          local moved = not origin
            or origin[1] ~= vim.api.nvim_get_current_win()
            or not vim.deep_equal(origin[2], vim.api.nvim_win_get_cursor(0))
          if moved then
            require('config.flash').at_cursor()
          end
        end,
      })
    end,
  },

  {
    'echasnovski/mini.bufremove',
    opts = {
      silent = true,
    },
    keys = {
      {
        '<leader>bd',
        function()
          local bd = require('mini.bufremove').delete

          if vim.bo.modified then
            local choice = vim.fn.confirm(('Save changes to %q?'):format(vim.fn.bufname()), '&Yes\n&No\n&Cancel')

            if choice == 1 then -- yes
              vim.cmd.write()
              bd(0)
            elseif choice == 2 then -- no
              bd(0, true)
            end
          else
            bd(0)
          end
        end,
        desc = 'Close buffer',
      },
      {
        '<leader>bD',
        function()
          require('mini.bufremove').delete(0, true)
        end,
        desc = 'Close! buffer',
      },
      {
        '<leader>bo',
        function()
          local bd = require('mini.bufremove').delete
          local unsaved_changes = function(buf)
            return vim.api.nvim_buf_get_option(buf, 'modified')
          end

          local close_bufs = function(bufs)
            for _, buf in ipairs(bufs) do
              if unsaved_changes(buf) then
                local prompt = ('Save changes to %q?'):format(vim.api.nvim_buf_get_name(buf))
                local choice = vim.fn.confirm(prompt, '&Yes\n&No\n&Cancel')

                if choice == 1 then -- yes
                  vim.api.nvim_buf_call(buf, function()
                    vim.cmd.write()
                  end)
                  bd(buf)
                elseif choice == 2 then -- no
                  bd(buf, true)
                end
              else
                bd(buf)
              end
            end
          end

          local current_buf = vim.fn.bufnr()
          local other_bufs = vim.tbl_filter(function(b)
            return b ~= current_buf
          end, vim.api.nvim_list_bufs())

          close_bufs(other_bufs)
        end,
        desc = 'Close other buffers',
      },
    },
  },

  {
    'echasnovski/mini.pairs',
    event = 'VeryLazy',
    opts = {},
    keys = {
      {
        '<leader>up',
        function()
          vim.g.minipairs_disable = not vim.g.minipairs_disable
          if vim.g.minipairs_disable then
            vim.notify('Disabled auto pairs', vim.log.levels.INFO)
          else
            vim.notify('Enabled auto pairs', vim.log.levels.INFO)
          end
        end,
        desc = 'Toggle auto pairs',
      },
    },
  },

  {
    'jghauser/mkdir.nvim',
  },

  {
    'AckslD/nvim-neoclip.lua',
    dependencies = {
      { 'nvim-telescope/telescope.nvim' },
    },
    config = function()
      require('neoclip').setup {
        enable_macro_history = false,
        initial_mode = 'normal',
        keys = {
          telescopcope = {
            n = {
              reply = '<c-q>',
            },
          },
        },
        on_select = {
          move_to_front = true,
        },
        preview = false,
      }
    end,
  },

  {
    'karb94/neoscroll.nvim',
    event = 'VeryLazy',
    opts = {
      mappings = {
        '<C-u>',
        '<C-d>',
        '<C-y>',
        '<C-e>',
        'zt',
        'zz',
        'zb',
      },
      duration_multiplier = 0.4,
    },
  },

  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    event = 'VeryLazy',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- If encountering errors, see telescope-fzf-native README for installation instructions
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` is used to run some command when the plugin is installed/updated.
        -- This is only run then, not every time Neovim starts up.
        build = 'make',

        -- `cond` is a condition used to determine whether this plugin should be
        -- installed and loaded.
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- Useful for getting pretty icons, but requires a Nerd Font.
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
      {
        'nvim-telescope/telescope-live-grep-args.nvim',
        -- Tracking master: the vim.tbl_flatten removal for nvim 0.12 is not
        -- in a tagged release yet (latest tag v1.1.0 predates it).
      },
    },
    config = function()
      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      local teleconfig = require('telescope.config').values
      local vimgrep_args = { unpack(teleconfig.vimgrep_arguments) }

      -- I want to search in hidden/dot files.
      table.insert(vimgrep_args, '--hidden')
      -- I don't want to search in the `.git` directory.
      table.insert(vimgrep_args, '--glob')
      table.insert(vimgrep_args, '!**/.git/*')

      require('telescope').setup {
        defaults = {
          vimgrep_arguments = vimgrep_args,
          initial_mode = 'normal',
          preview = {
            hide_on_startup = true,
          },
          layout_strategy = 'vertical',
          layout_config = {
            vertical = {
              width = 0.9,
              preview_height = 0.70,
            },
          },
          path_display = { filename_first = { reverse_directories = true } },
          mappings = {
            n = {
              ['q'] = require('telescope.actions').close,
              ['<M-p>'] = require('telescope.actions.layout').toggle_preview,
              ['<C-n>'] = require('telescope.actions').move_selection_next,
              ['<C-p>'] = require('telescope.actions').move_selection_previous,
              ['<C-s>'] = require('telescope.actions').select_vertical,
              ['<C-h>'] = require('telescope.actions').select_horizontal,
              ['<C-v>'] = false,
              ['<C-x>'] = false,
            },
            i = {
              ['<M-p>'] = require('telescope.actions.layout').toggle_preview,
              ['<C-n>'] = require('telescope.actions').move_selection_next,
              ['<C-p>'] = require('telescope.actions').move_selection_previous,
              ['<C-s>'] = require('telescope.actions').select_vertical,
              ['<C-h>'] = require('telescope.actions').select_horizontal,
              ['<C-v>'] = false,
              ['<C-x>'] = false,
            },
          },
        },
        pickers = {
          find_files = {
            find_command = { 'rg', '--files', '--hidden', '--glob', '!**/.git/*' },
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
          live_grep_args = {
            auto_quoting = false,
            mappings = {
              i = {
                ['<C-k>'] = require('telescope-live-grep-args.actions').quote_prompt(),
                ['<C-i>'] = require('telescope-live-grep-args.actions').quote_prompt { postfix = ' --iglob ' },
              },
            },
          },
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
      pcall(require('telescope').load_extension, 'live_grep_args')

      -- Upstream bug: with auto_quoting off, an unterminated quote leaves the
      -- fragment nil and prompt_parser.lua:139 throws while concatenating it.
      local prompt_parser = require 'telescope-live-grep-args.prompt_parser'
      local parse = prompt_parser.parse
      prompt_parser.parse = function(prompt, auto_quoting)
        local ok, parts = pcall(parse, prompt, auto_quoting)
        return ok and parts or { prompt }
      end

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'

      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = 'Help' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = 'Keymaps' })

      vim.keymap.set('n', '<leader>sF', function()
        builtin.find_files { initial_mode = 'insert' }
      end, { desc = 'Files' })

      vim.keymap.set('n', '<leader>sf', function()
        builtin.find_files { cwd = vim.fn.expand '%:p:h' }
      end, { desc = 'Sibling files' })

      vim.keymap.set('n', '<leader>sb', function()
        builtin.buffers {
          sort_lastused = true,
          sort_mru = true,
          ignore_current_buffer = true,
          initial_mode = 'normal',
        }
      end, { desc = 'Buffers' })

      vim.keymap.set('n', '<leader>st', builtin.builtin, { desc = 'Telescope builtins' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = 'Current word' })

      vim.keymap.set('n', '<leader>sW', function()
        builtin.grep_string {
          grep_open_files = true,
        }
      end, { desc = 'Current word' })

      vim.keymap.set('n', '<leader>sg', function()
        require('telescope').extensions.live_grep_args.live_grep_args { initial_mode = 'insert' }
      end, { desc = 'By grep' })

      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = 'Diagnostics' })
      vim.keymap.set('n', '<leader>sr', function()
        builtin.resume { initial_mode = 'normal' }
      end, { desc = 'Resume' })

      vim.keymap.set('n', '<leader>sR', function()
        builtin.oldfiles {
          cwd_only = true,
          tiebreak = function(curr_entry, existing_entry)
            -- Most recent first. When searching score is null.
            return (curr_entry.score or 0) < (existing_entry.score or 0)
          end,
        }
      end, {
        desc = 'Recent Files',
      })

      vim.keymap.set('n', '<leader>ft', function()
        builtin.filetypes {
          initial_mode = 'insert',
        }
      end, { desc = 'File types' })

      vim.keymap.set('n', '<leader>:', '<cmd>Telescope command_history<cr>', { desc = 'Command History' })

      vim.keymap.set('n', '<leader>.', function()
        builtin.find_files {
          initial_mode = 'insert',
        }
      end, { desc = 'Search Files' })

      vim.keymap.set('n', '<leader>,', function()
        builtin.buffers {
          sort_lastused = true,
          sort_mru = true,
          ignore_current_buffer = true,
          initial_mode = 'normal',
        }
      end, { desc = 'Search buffers' })

      vim.keymap.set('n', '<leader>gC', builtin.git_commits, { desc = 'Project commits' })
      vim.keymap.set('n', '<leader>gc', builtin.git_bcommits, { desc = 'Buffer commits' })
      vim.keymap.set('n', '<leader>gB', builtin.git_branches, { desc = 'Branches' })
      -- Bare repo + worktree setup: the parent dir is not a git repo, so we must resolve
      -- the worktree toplevel explicitly. Without cwd, Telescope falls through to try_worktrees
      -- and errors. expand_dir=false avoids -uall which causes a plenary oneshot channel
      -- race condition when there are many untracked files.
      vim.keymap.set('n', '<leader>gs', function()
        local toplevel = vim.fn.systemlist 'git rev-parse --show-toplevel 2>/dev/null'
        if not toplevel[1] then
          vim.notify('Not inside a git worktree', vim.log.levels.WARN)
          return
        end
        builtin.git_status {
          cwd = toplevel[1],
          expand_dir = false,
        }
      end, { desc = 'Status' })

      -- Slightly advanced example of overriding default behavior and theme
      vim.keymap.set('n', '<leader>/', function()
        -- You can pass additional configuration to Telescope to change the theme, layout, etc.
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          initial_mode = 'insert',
          layout_config = {
            width = 0.60,
          },
          previewer = false,
          prompt_title = 'Grep in Buffer',
        })
      end, { desc = 'Grep in buffer' })

      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set('n', '<leader>s/', function()
        builtin.live_grep {
          grep_open_files = true,
          initial_mode = 'insert',
          prompt_title = 'Grep in Open Buffers',
        }
      end, { desc = 'Grep in Open Buffers' })

      vim.keymap.set('n', 'gd', require('telescope.builtin').lsp_definitions, { desc = 'Goto Definition' })
      vim.keymap.set('n', 'gr', require('telescope.builtin').lsp_references, { desc = 'Goto References' })
      vim.keymap.set('n', 'gI', require('telescope.builtin').lsp_implementations, { desc = 'Goto Implementation' })
      vim.keymap.set('n', '<leader>D', require('telescope.builtin').lsp_type_definitions, { desc = 'Type Definition' })
      vim.keymap.set('n', '<leader>ss', require('telescope.builtin').lsp_document_symbols, { desc = 'Document symbols' })
      vim.keymap.set('n', '<leader>sS', require('telescope.builtin').lsp_dynamic_workspace_symbols, { desc = 'Workspace Symbols' })

      vim.keymap.set('n', '<leader>sc', '<cmd>Telescope neoclip<cr>', { desc = 'Clipboard' })
      vim.keymap.set('v', '<leader>sc', '<cmd>Telescope neoclip<cr>', { desc = 'Clipboard' })
    end,
  },

  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VeryLazy',
    config = function()
      local wk = require 'which-key'
      wk.setup()

      -- TODO: Add mini-surround

      -- Document existing key chains
      wk.add {
        { 'g', group = '+goto' },
        { 's', group = '+surround' },
        { 'z', group = '+fold' },
        { ']', group = '+next' },
        { '[', group = '+prev' },
        { '<leader>', group = '+Leader' },
        { '<leader>b', group = 'Buffer' },
        { '<leader>c', group = 'Code' },
        { '<leader>f', group = 'File' },
        { '<leader>g', group = 'Git' },
        { '<leader>gb', group = 'Blame' },
        { '<leader>gd', group = 'Diff' },
        { '<leader>gh', group = 'Hunk' },
        { '<leader>go', group = 'Open' },
        { '<leader>r', group = 'Rest' },
        { '<leader>s', group = 'Search' },
        { '<leader>t', group = 'Test' },
        { '<leader>u', group = 'UI' },
        { '<leader>x', group = 'X Ray' },
      }
    end,
  },

  { -- Highlight other instances of the word under your cursor.
    'RRethy/vim-illuminate',
    event = 'VimEnter',
    opts = {
      delay = 200,
      large_file_cutoff = 2000,
      large_file_overrides = {
        providers = { 'lsp' },
      },
    },
    config = function(_, opts)
      require('illuminate').configure(opts)

      local function map(key, dir, buffer)
        vim.keymap.set('n', key, function()
          require('illuminate')['goto_' .. dir .. '_reference'](true)
          require('config.flash').at_cursor()
        end, { desc = dir:sub(1, 1):upper() .. dir:sub(2) .. ' Reference', buffer = buffer })
      end

      map(']]', 'next')
      map('[[', 'prev')

      -- also set it after loading ftplugins, since a lot overwrite [[ and ]]
      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          local buffer = vim.api.nvim_get_current_buf()
          map(']]', 'next', buffer)
          map('[[', 'prev', buffer)
        end,
      })
    end,
    keys = {
      { ']]', desc = 'Next Reference' },
      { '[[', desc = 'Prev Reference' },
    },
  },

  { -- Symbols outline sidebar
    'stevearc/aerial.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    cmd = { 'AerialToggle', 'AerialOpen' },
    keys = {
      { '<leader>co', '<cmd>AerialToggle! right<cr>', desc = 'Code Outline' },
    },
    opts = {
      layout = { default_direction = 'right', min_width = 30 },
      filter_kind = {
        'Class',
        'Constructor',
        'Enum',
        'Function',
        'Interface',
        'Module',
        'Method',
        'Struct',
        'Constant',
        'Variable',
      },
    },
  },

  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  { -- Seamlessly navigate between Tmux and Nvim panes
    'christoomey/vim-tmux-navigator',
    -- buho runs each pane as its own tmux window, so tmux has no pane to move to
    cond = vim.env.BUHO_PANE == nil,
    cmd = {
      'TmuxNavigateLeft',
      'TmuxNavigateDown',
      'TmuxNavigateUp',
      'TmuxNavigateRight',
      'TmuxNavigatePrevious',
    },
    keys = {
      { '<c-h>', '<cmd><C-U>TmuxNavigateLeft<cr>' },
      { '<c-j>', '<cmd><C-U>TmuxNavigateDown<cr>' },
      { '<c-k>', '<cmd><C-U>TmuxNavigateUp<cr>' },
      { '<c-l>', '<cmd><C-U>TmuxNavigateRight<cr>' },
      { '<c-\\>', '<cmd><C-U>TmuxNavigatePrevious<cr>' },
    },
  },

  { -- Ctrl-h/j/k/l across Neovim splits and buho panes
    dir = buho_navigator,
    name = 'vim-buho-navigator',
    cond = vim.env.BUHO_PANE ~= nil and vim.fn.isdirectory(buho_navigator) == 1,
    lazy = false,
  },
}
