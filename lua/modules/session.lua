-- ===========================================================================
-- 会话（工作区）管理
-- 自动保存/恢复：打开的文件、分屏布局、光标位置、当前工作目录
-- 存储位置：stdpath("state")/sessions/last.vim
-- ===========================================================================

local M = {}

-- 单个自动会话文件（全局只保留最近一次）
local function session_file()
  local dir = vim.fn.stdpath("state") .. "/sessions"
  if vim.fn.isdirectory(dir) == 0 then
    vim.fn.mkdir(dir, "p")
  end
  return dir .. "/last.vim"
end

-- 这些 buffer 不写入会话（插件 UI、空占位等）
local function is_persistable(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end

  -- 必须是正常文件缓冲区
  if vim.bo[bufnr].buftype ~= "" then
    return false
  end

  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" then
    return false
  end

  local skip_ft = {
    NvimTree = true,
    lazy = true,
    mason = true,
    alpha = true,
    dashboard = true,
    tackle = true,
    TelescopePrompt = true,
    help = true,
    qf = true,
  }
  if skip_ft[vim.bo[bufnr].filetype] then
    return false
  end

  -- 临时/只读文件跳过
  if vim.bo[bufnr].buflisted == false then
    return false
  end

  return true
end

---保存当前工作区
---@param silent boolean|nil 是否静默（自动保存时不弹提示）
function M.save(silent)
  -- 没有任何可保存的缓冲区时，不要用空会话覆盖原有会话
  local persistable = 0
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if is_persistable(bufnr) then
      persistable = persistable + 1
    end
  end

  if persistable == 0 then
    if not silent then
      vim.notify("没有可保存的缓冲区", vim.log.levels.INFO, { title = "Session" })
    end
    return false
  end

  local file = session_file()

  -- 参考 :help mksession 的推荐选项组合
  -- buffers = 保存所有缓冲区（否则只保存窗口里可见的）
  -- winsize = 保存窗口尺寸，否则恢复后布局比例会变
  local ok, err = pcall(vim.cmd, table.concat({
    "silent! mksession! " .. vim.fn.fnameescape(file),
  }))

  if not ok then
    if not silent then
      vim.notify("保存会话失败: " .. tostring(err), vim.log.levels.ERROR, { title = "Session" })
    end
    return false
  end

  if not silent then
    vim.notify("工作区已保存", vim.log.levels.INFO, { title = "Session", timeout = 1500 })
  end
  return true
end

---恢复上次的工作区
function M.restore()
  local file = session_file()

  if vim.fn.filereadable(file) == 0 then
    vim.notify("没有已保存的工作区", vim.log.levels.INFO, { title = "Session" })
    return false
  end

  -- 在恢复前先确保会话选项生效
  vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,terminal"

  local ok, err = pcall(vim.cmd, "silent! source " .. vim.fn.fnameescape(file))
  if not ok then
    vim.notify("恢复工作区失败: " .. tostring(err), vim.log.levels.ERROR, { title = "Session" })
    return false
  end

  vim.notify("工作区已恢复", vim.log.levels.INFO, { title = "Session", timeout = 1500 })
  return true
end

---删除已保存的工作区
function M.delete()
  local file = session_file()
  if vim.fn.filereadable(file) == 1 then
    vim.fn.delete(file)
    vim.notify("已删除保存的工作区", vim.log.levels.INFO, { title = "Session", timeout = 1500 })
  else
    vim.notify("没有已保存的工作区", vim.log.levels.INFO, { title = "Session" })
  end
end

---是否应该在启动时自动恢复
---@return boolean
local function should_auto_restore()
  -- 有会话文件才谈得上恢复
  if vim.fn.filereadable(session_file()) == 0 then
    return false
  end

  -- 启动时带了文件参数（nvim foo.cpp）→ 不恢复，避免覆盖用户的显式意图
  if #vim.fn.argv() > 0 then
    return false
  end

  return true
end

---启动时是否使用了 -c / --cmd / -S 之类的一次性命令
---@return boolean
local function has_startup_commands()
  for _, arg in ipairs(vim.v.argv) do
    if arg == "-c" or arg == "--cmd" or arg == "-S" or arg == "-s" then
      return true
    end
    -- 合并写法：-cCommand / --cmd=Command
    if arg:match("^%-c.") or arg:match("^%-%-cmd=") then
      return true
    end
  end
  return false
end

---注册自动保存 / 自动恢复的自动命令
function M.setup()
  vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,terminal"

  -- 启动时自动恢复
  vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("SessionAutoRestore", { clear = true }),
    nested = true,
    once = true,
    callback = function()
      -- 用了 -c / --cmd / -S 给了自定义命令时不恢复
      if has_startup_commands() then
        return
      end

      if not should_auto_restore() then
        return
      end

      -- 稍微延迟，等 lazy.nvim 把 UI 插件装好再恢复布局
      vim.defer_fn(function()
        M.restore_quiet()
      end, 60)
    end,
    desc = "启动时自动恢复上次工作区",
  })

  -- 退出时自动保存
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("SessionAutoSave", { clear = true }),
    callback = function()
      M.save(true)
    end,
    desc = "退出时自动保存工作区",
  })
end

---静默恢复（不弹通知，用于启动时）
function M.restore_quiet()
  local file = session_file()
  if vim.fn.filereadable(file) == 0 then
    return false
  end

  local ok = pcall(vim.cmd, "silent! source " .. vim.fn.fnameescape(file))
  if ok then
    -- 恢复后把焦点交给主编辑区，而不是停在文件树里
    vim.schedule(function()
      pcall(function()
        require("modules.panes").focus_main()
      end)
    end)
  end
  return ok
end

return M
