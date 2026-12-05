-- 主题配置
return {
  -- Tokyo Night 主题
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      vim.cmd([[colorscheme tokyonight-storm]])
    end,
  },

  -- Catppuccin 主题
  -- ⚠ 已停用：本项目实际使用 tokyonight-storm，catppuccin 从未被 :colorscheme 调用，
  --    却以 priority=1000 抢占启动早期加载位次，纯属空转开销。
  --    如需切换回 catppuccin，取消下方注释、删除上面的 tokyonight 段即可。
  -- {
  --   "catppuccin/nvim",
  --   name = "catppuccin",
  --   priority = 1000,
  --   opts = {
  --     flavour = "frappe",
  --     transparent_background = true
  --   },
  --   config = function(_, opts)
  --     require("catppuccin").setup(opts)
  --     vim.cmd.colorscheme("catppuccin")
  --   end,
  -- },
}
