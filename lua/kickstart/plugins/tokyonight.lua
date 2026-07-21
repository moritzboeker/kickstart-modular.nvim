return {
  {
    "folke/tokyonight.nvim",
    name = "tokyonight",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        transparent = false,
        terminal_colors = true,
        styles = {
          comments = { italic = true },
          keywords = { italic = false },
          functions = { bold = true },
          variables = {},
        },
        day_brightness = 0.4,
        dim_inactive = true,
        -- Change the "hint" color to the "orange" color, and make the "error" color bright red
        on_colors = function(colors)
          colors.hint = colors.orange
          colors.error = "#ff0000"
        end,
      })
      -- Apply startup theme via GNOME detection
      local function apply_tokyonight_theme()
        local handle = io.popen("gsettings get org.gnome.desktop.interface color-scheme")
        if not handle then return end
        local result = handle:read("*a")
        handle:close()

        if result:match("dark") then
          vim.o.background = "dark"
          vim.cmd.colorscheme("tokyonight-night")
          vim.api.nvim_set_hl(0, "DiffText", {}) -- This highlighting was bothering me -> deactivate
        else
          vim.o.background = "light"
          vim.cmd.colorscheme("tokyonight-day")
          vim.api.nvim_set_hl(0, "DiffText", {}) -- This highlighting was bothering me -> deactivate
        end
      end

      apply_tokyonight_theme()

      -- Re-apply when focus is gained
      vim.api.nvim_create_autocmd("FocusGained", {
        callback = apply_tokyonight_theme,
      })
    end,
  },
}
