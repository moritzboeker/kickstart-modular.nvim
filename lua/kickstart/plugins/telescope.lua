-- NOTE: Plugins can specify dependencies.
--
-- The dependencies are proper plugin specifications as well - anything
-- you do for a plugin at the top level, you can do for a dependency.
--
-- Use the `dependencies` key to specify the dependencies of a particular plugin

return {
  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    branch = '0.1.x',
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
      {
        'nvim-tree/nvim-web-devicons',
        enabled = vim.g.have_nerd_font,
        opts = {
          default = true,
          override = {
            rst = { icon = '󰬙', color = '#519aba', name = 'Rst' },
            test = { icon = '󰙨', color = '#519aba', name = 'Test' },
            lts2map = { icon = '󰍍', color = '#519aba', name = 'Lts2map' },
          },
        },
      },
      {
        'bi0ha2ard/telescope-ros.nvim',
      },
      {
        'princejoogie/dir-telescope.nvim',
      },
    },
    config = function()
      -- Telescope is a fuzzy finder that comes with a lot of different things that
      -- it can fuzzy find! It's more than just a "file finder", it can search
      -- many different aspects of Neovim, your workspace, LSP, and more!
      --
      -- The easiest way to use Telescope, is to start by doing something like:
      --  :Telescope help_tags
      --
      -- After running this command, a window will open up and you're able to
      -- type in the prompt window. You'll see a list of `help_tags` options and
      -- a corresponding preview of the help.
      --
      -- Two important keymaps to use while in Telescope are:
      --  - Insert mode: <c-/>
      --  - Normal mode: ?
      --
      -- This opens a window that shows you all of the keymaps for the current
      -- Telescope picker. This is really useful to discover what Telescope can
      -- do as well as how to actually do it!

      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      -- Returns a Telescope action that closes the current picker and opens builtin `name` in the same cwd
      local function switch_picker(name)
        return function(prompt_bufnr)
          local cwd = require('telescope.actions.state').get_current_picker(prompt_bufnr).cwd
          require('telescope.actions').close(prompt_bufnr)
          require('telescope.builtin')[name] { cwd = cwd }
        end
      end

      require('telescope').setup {
        -- You can put your default mappings / updates / etc. in here
        --  All the info you're looking for is in `:help telescope.setup()`
        --
        -- defaults = {
        --   mappings = {
        --     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
        --   },
        -- },
        -- <C-f> / <C-g>: switch between find_files and live_grep, keeping the picker's directory
        -- (e.g. the package picked via <leader>srf or the directory picked via <leader>sdf)
        pickers = {
          find_files = { mappings = { i = { ['<C-g>'] = switch_picker 'live_grep' }, n = { ['<C-g>'] = switch_picker 'live_grep' } } },
          live_grep = { mappings = { i = { ['<C-f>'] = switch_picker 'find_files' }, n = { ['<C-f>'] = switch_picker 'find_files' } } },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
          ['ros'] = {
              colcon = "colcon" -- Must be in $PATH
              -- colcon = vim.loop.os_homedir() .. "/venvs/colcon/bin/colcon", -- or run directly from a venv
          },
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
      pcall(require('telescope').load_extension, 'ros')
      pcall(require('telescope').load_extension, 'dir')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>gb', builtin.git_branches, { desc = 'Search [G]it [B]ranches' })
      vim.keymap.set('n', '<leader>gc', builtin.git_commits, { desc = 'Search [G]it [C]ommits' })
      vim.keymap.set('n', '<leader>gf', builtin.git_files, { desc = 'Search [G]it [F]iles' })
      vim.keymap.set('n', '<leader>gs', builtin.git_stash, { desc = 'Search [G]it [S]tash' })
      vim.keymap.set('n', '<leader>qf', builtin.quickfix, { desc = 'Search [Q]uick [F]ix' })
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

      -- Slightly advanced example of overriding default behavior and theme
      vim.keymap.set('n', '<leader>/', function()
        -- You can pass additional configuration to Telescope to change the theme, layout, etc.
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = '[/] Fuzzily search in current buffer' })

      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set('n', '<leader>s/', function()
        builtin.live_grep {
          grep_open_files = true,
          prompt_title = 'Live Grep in Open Files',
        }
      end, { desc = '[S]earch [/] in Open Files' })

      -- Shortcut for searching your Neovim configuration files
      vim.keymap.set('n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })

      -- Shortcut for searching ROS packages and find files in selected package 
      vim.keymap.set('n', '<leader>srf', function()
        require('telescope').extensions.ros.packages{cwd="/home/moritz/git/dev/nav2_ws/"}
      end, { desc = '[S]earch [R]OS packages and [F]ind files in selected package'})

      -- Shortcut for searching directories and live grep or finding files in selected directory
      vim.keymap.set("n", "<leader>sdg", "<cmd>Telescope dir live_grep<CR>", { noremap = true, silent = true, desc = '[S]earch [D]irectories and live [G]rep in selected directory'})
      vim.keymap.set("n", "<leader>sdf", "<cmd>Telescope dir find_files<CR>", { noremap = true, silent = true, desc = '[S]earch [D]irectories and [F]ind files in selected directory'})

      -- Two-stage search: 1) filter files, 2) <CR> (Enter) live greps in all files still matching the prompt
      -- Filter uses fzf syntax (telescope-fzf-native), not globs:
      --   .cpp$               path ends in `.cpp`
      --   .cpp$ | .hpp$       either ending
      --   src/ .cpp$ !test    under `src/`, ends in `.cpp`, no `test` in path
      vim.keymap.set('n', '<leader>sfg', function()
        local actions = require 'telescope.actions'
        local action_state = require 'telescope.actions.state'
        builtin.find_files {
          prompt_title = 'Filter Files (<CR> grep in all matches)',
          attach_mappings = function(prompt_bufnr)
            actions.select_default:replace(function()
              local picker = action_state.get_current_picker(prompt_bufnr)
              local files = {}
              for entry in picker.manager:iter() do
                table.insert(files, entry.path or entry.value)
              end
              actions.close(prompt_bufnr)
              if vim.tbl_isempty(files) then
                vim.notify('No files matched', vim.log.levels.WARN)
                return
              end
              vim.schedule(function()
                builtin.live_grep {
                  search_dirs = files,
                  prompt_title = ('Live Grep in %d files'):format(#files),
                }
              end)
            end)
            return true
          end,
        }
      end, { desc = '[S]earch [F]iles, then live [G]rep in all matches' })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
