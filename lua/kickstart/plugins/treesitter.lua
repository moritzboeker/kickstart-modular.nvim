return {
  { -- Highlight, edit, and navigate code
    -- `main` is a full rewrite for nvim 0.12+; the old `master` branch is frozen and
    -- crashes on nvim 0.11+ (its query directives expect a single TSNode per capture).
    -- Requires the `tree-sitter` CLI (>= 0.26.1) and a C compiler. See `:help nvim-treesitter`
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- main does not support lazy-loading
    build = ':TSUpdate',
    config = function()
      local parsers = {
        'bash',
        'c',
        'cmake',
        'cpp',
        'diff',
        'dockerfile',
        'html',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'python',
        'query',
        'rust',
        'toml',
        'vim',
        'vimdoc',
        'yaml',
      }
      -- Async, and a no-op for parsers that are already installed
      require('nvim-treesitter').install(parsers)

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('kickstart-treesitter', { clear = true }),
        callback = function(args)
          -- vim.treesitter.start() errors when no parser exists for the filetype
          if not pcall(vim.treesitter.start, args.buf) then
            return
          end
          -- Experimental indentation provided by nvim-treesitter
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
