-- 文件管理
return {
  -- NvimTree 文件树
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("nvim-tree").setup({
        -- 左侧常驻侧栏（由 edgy.nvim 托管位置与尺寸）
        view = {
          width = 30,
          side = "left",
          -- 关闭浮动窗口，改为编辑区左侧的固定分栏（VSCode 风格）
          float = {
            enable = false,
            quit_on_focus_loss = false,
          },
        },
        renderer = {
          group_empty = true,
          highlight_git = true,
          highlight_opened_files = "none",
          root_folder_label = ":~:s?$?/..",
          indent_markers = {
            enable = true,
          },
          icons = {
            show = {
              file = true,
              folder = true,
              folder_arrow = true,
              git = true,
            },
          },
        },
        -- 打开文件的行为
        actions = {
          open_file = {
            quit_on_open = false,      -- 打开文件后文件树保持展开（VSCode 行为）
            resize_window = true,      -- 打开后自动收缩侧栏，把空间让给代码
            eject = true,
          },
        },
        -- 启用文件弹出菜单（右键菜单）
        hijack_directories = {
          enable = true,
          auto_open = true,
        },
        update_focused_file = {
          enable = true,
          update_root = true,
        },
        git = {
          enable = true,
          ignore = false,
          timeout = 500,
        },
        filesystem_watchers = {
          enable = true,
          debounce_delay = 50,
          ignore_dirs = {},
        },
        on_attach = function(bufnr)
          local api = require("nvim-tree.api")

          -- 使用 nvim-tree 官方推荐的方式挂载默认键位
          -- （m=书签、y=复制文件名、a=新建、d=删除、r=重命名、g?=帮助 等全部原生可用）
          api.config.mappings.default_on_attach(bufnr)

          -- 仅保留两处必要的增强：打开文件后自动把焦点交给编辑区
          local function open_then_focus(node)
            if not node then
              return
            end

            api.node.open.edit(node)

            -- 打开「文件」时跳到主编辑区；打开「目录」则留在树里继续浏览
            if node.type ~= "directory" then
              vim.schedule(function()
                require("modules.panes").focus_main()
              end)
            end
          end

          vim.keymap.set("n", "<CR>", function()
            open_then_focus(api.tree.get_node_under_cursor())
          end, { buffer = bufnr, noremap = true, silent = true, desc = "NvimTree 打开" })

          vim.keymap.set("n", "o", function()
            open_then_focus(api.tree.get_node_under_cursor())
          end, { buffer = bufnr, noremap = true, silent = true, desc = "NvimTree 打开" })

          -- ESC 关闭文件树（原生 q 也可关闭）
          vim.keymap.set("n", "<Esc>", function()
            api.tree.close()
          end, { buffer = bufnr, noremap = true, silent = true, desc = "NvimTree 关闭" })
        end,
      })
    end,
  },
}
