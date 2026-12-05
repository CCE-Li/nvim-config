-- 边缘栏布局管理（VSCode 风格固定侧栏）
-- edgy.nvim 把指定 filetype 的窗口"钉"在编辑器四边，
-- 由它统一托管位置、尺寸、折叠与焦点，避免各插件各开各的浮窗。
return {
  {
    "folke/edgy.nvim",
    event = "VeryLazy",
    init = function()
      -- edgy 官方建议：只能配合全局状态栏才能完整折叠边栏
      vim.opt.laststatus = 3
      -- 打开边栏时主编辑区不跳动
      vim.opt.splitkeep = "screen"
    end,
    opts = {
      animate = { enabled = false },
      close_when_all_hidden = true,
      exit_when_last = true,
      -- 不显示 edgy 自带的 winbar（顶部那行标题条）
      wo = { winbar = false },

      -- 边栏内的按键（覆盖默认，避免与 smart-splits 的 <A-hjkl> 冲突）
      keys = {
        q = false,
        Q = false,
        ["<C-q>"] = false,
        -- 用 Alt + hjkl 调整边栏宽高，与主编辑区的 smart-splits 手感一致
        ["<A-h>"] = function(win) win:resize("width", -2) end,
        ["<A-l>"] = function(win) win:resize("width", 2) end,
        ["<A-k>"] = function(win) win:resize("height", 2) end,
        ["<A-j>"] = function(win) win:resize("height", -2) end,
        -- 跳到编辑区
        ["<C-l>"] = function() require("edgy").goto_main() end,
      },

      left = {
        -- 文件树：固定占满左侧栏
        {
          ft = "NvimTree",
          title = "资源管理器",
          pinned = true,
          collapsed = false,
          size = { height = 1.0, width = 0.22 },
          open = "NvimTreeOpen",
        },
      },

      bottom = {
        -- 快速修复列表
        {
          ft = "qf",
          title = "QuickFix",
          size = { height = 0.25 },
        },
        -- 终端（仅非浮动窗口）
        {
          ft = "toggleterm",
          title = "终端",
          size = { height = 0.3 },
          filter = function(_, win)
            return vim.api.nvim_win_get_config(win).relative == ""
          end,
        },
        -- 帮助文档
        {
          ft = "help",
          title = "帮助",
          size = { height = 0.3 },
          filter = function(buf)
            return vim.bo[buf].buftype == "help"
          end,
        },
      },

      right = {
        -- LSP 符号 / 诊断面板（若安装了 trouble.nvim 才生效）
        {
          ft = "trouble",
          title = "诊断",
          pinned = true,
          collapsed = true,
          size = { width = 0.25 },
          open = "Trouble toggle",
        },
      },
    },
  },
}
