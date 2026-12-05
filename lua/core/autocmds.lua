-- 新建 cpp 不再自动插入模板。
-- 改为按需展开：在 .cpp 文件中输入 acm，补全菜单中选中即可插入 ACM 模板。
-- （snippet 定义见 lua/snippets/cpp.lua，通过 LuaSnip + blink.cmp 提供）
-- 如需恢复自动插入，取消下方注释：
-- vim.api.nvim_create_autocmd("BufNewFile", {
--   pattern = "*.cpp",
--   callback = function()
--     require("modules.acm").insert_template()
--   end,
-- })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(args)
    local opts = {
      tabstop = 4,
      shiftwidth = 4,
      softtabstop = 4,
      expandtab = true,
    }

    for key, value in pairs(opts) do
      vim.opt_local[key] = value
    end

    vim.bo[args.buf].commentstring = "# %s"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function()
    local opts = {
      tabstop = 2,
      shiftwidth = 2,
      softtabstop = 2,
      expandtab = true,
    }

    for key, value in pairs(opts) do
      vim.opt_local[key] = value
    end
  end,
})

