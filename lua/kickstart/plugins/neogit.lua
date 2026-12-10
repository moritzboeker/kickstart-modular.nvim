local function default_remote_branch()
  local ref = vim.fn.systemlist('git rev-parse --abbrev-ref origin/HEAD')[1]
  if vim.v.shell_error == 0 and ref and ref ~= 'origin/HEAD' then
    return ref
  end
  for _, candidate in ipairs { 'origin/main', 'origin/master' } do
    vim.fn.system { 'git', 'rev-parse', '--verify', '--quiet', candidate }
    if vim.v.shell_error == 0 then
      return candidate
    end
  end
  return nil
end

return {
  'NeogitOrg/neogit',
  dependencies = {
    'nvim-lua/plenary.nvim', -- required
    'sindrets/diffview.nvim', -- optional
    'nvim-telescope/telescope.nvim', -- optional
  },
  keys = {
    { "<leader>ng", "<cmd>Neogit<CR>", desc = "Neogit" },
    { "<leader>df", "<cmd>DiffviewOpen<CR>", desc = "DiffviewOpen" },
    { "<leader>dc","<cmd>DiffviewClose<CR>", desc = "DiffviewClose" },
    { "<leader>tf", "<cmd>DiffviewToggleFiles<CR>", desc = "DiffviewToggleFiles" },
    { "<leader>fh", "<cmd>DiffviewFileHistory %<CR>", desc = "DiffviewFileHistory (current file)" },
    { "<leader>fha", "<cmd>DiffviewFileHistory<CR>", desc = "DiffviewFileHistory (whole history)" },
    {
      "<leader>dh",
      function()
        local base = default_remote_branch()
        if not base then
          vim.notify("No origin/main or origin/master found", vim.log.levels.WARN)
          return
        end
        vim.cmd("DiffviewFileHistory --range=" .. base .. "...HEAD")
      end,
      desc = "DiffviewFileHistory (PR commits vs default branch)",
    },
  },
  config = function()
    require("neogit").setup {
      status = {
        recent_commit_count = 100,
      },
      sections = {
        recent = { folded = false, hidden = false },
      },
    }
  end,
}
