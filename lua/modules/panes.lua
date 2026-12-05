local M = {}

local zoom_state = {
  active = false,
  restore_cmd = nil,
  win = nil,
}

local function pwsh_escape_single_quotes(value)
  return tostring(value):gsub("'", "''")
end

local function current_target_dir()
  if vim.bo.buftype == "terminal" then
    return vim.fn.getcwd()
  end

  local file_path = vim.fn.expand("%:p")
  if file_path == nil or file_path == "" or file_path:match("^term://") then
    return vim.fn.getcwd()
  end

  return vim.fn.fnamemodify(file_path, ":h")
end

function M.split_right()
  vim.cmd("vsplit")
end

function M.split_down()
  vim.cmd("split")
end

function M.close_current()
  if vim.fn.winnr("$") == 1 then
    vim.notify("当前只剩一个窗格了", vim.log.levels.INFO)
    return
  end

  vim.cmd("close")
end

function M.equalize()
  vim.cmd("wincmd =")
end

function M.toggle_zoom()
  local current_win = vim.api.nvim_get_current_win()

  if zoom_state.active and zoom_state.win == current_win and zoom_state.restore_cmd then
    vim.cmd(zoom_state.restore_cmd)
    zoom_state.active = false
    zoom_state.restore_cmd = nil
    zoom_state.win = nil
    vim.notify("窗格布局已还原", vim.log.levels.INFO)
    return
  end

  zoom_state.restore_cmd = vim.fn.winrestcmd()
  zoom_state.win = current_win
  zoom_state.active = true

  vim.cmd("wincmd |")
  vim.cmd("wincmd _")
  vim.notify("当前窗格已最大化", vim.log.levels.INFO)
end

function M.open_terminal_bottom()
  local target_dir = current_target_dir()

  vim.cmd("botright split")
  vim.cmd("resize 15")
  vim.cmd("terminal")

  local job_id = vim.b.terminal_job_id
  if job_id then
    vim.fn.chansend(job_id, {
      "Set-Location -LiteralPath '" .. pwsh_escape_single_quotes(target_dir) .. "'\r",
    })
  end

  vim.cmd("startinsert")
end

-- ======================== 侧栏 <-> 编辑区 焦点管理 ========================
-- edgy 托管的侧栏窗口带 winfixwidth，不能用简单的 wincmd h/l 跳转，
-- 这里显式识别「侧栏窗口」与「主编辑窗口」再做切换。

-- 这些 filetype 视为侧栏/辅助面板，不算主编辑区
local SIDEBAR_FILETYPES = {
  NvimTree = true,
  qf = true,
  help = true,
  toggleterm = true,
  trouble = true,
  lazy = true,
  mason = true,
}

local function is_sidebar_win(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype

  if SIDEBAR_FILETYPES[ft] then
    return true
  end

  -- edgy 边栏窗口的特征：winfixwidth 或被 edgy 标记
  if vim.w[win].edgy_win or vim.wo[win].winfixwidth then
    return true
  end

  -- 终端/提示类特殊 buffer 也不算主编辑区
  if bt == "terminal" or bt == "prompt" or bt == "quickfix" or bt == "help" then
    return true
  end

  return false
end

---找到主编辑窗口（优先当前 tab 内第一个非侧栏窗口）
local function find_main_window()
  local wins = vim.api.nvim_tabpage_list_wins(0)

  -- 优先返回上一次在该标签页用过的编辑窗口
  for _, win in ipairs(wins) do
    if win == vim.g.__dsh_last_main_win and vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].buftype == "" and not is_sidebar_win(win) then
        return win
      end
    end
  end

  for _, win in ipairs(wins) do
    if not is_sidebar_win(win) then
      return win
    end
  end

  return nil
end

---切到主编辑区
function M.focus_main()
  local win = find_main_window()
  if win then
    vim.api.nvim_set_current_win(win)
    return true
  end
  return false
end

---切到左侧栏（若未打开则先打开文件树）
function M.focus_sidebar()
  -- 先看当前 tab 里是否已有文件树窗口
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if ft == "NvimTree" then
      vim.api.nvim_set_current_win(win)
      return true
    end
  end

  -- 没有则打开（edgy 会把它放到左侧固定栏）
  local ok = pcall(vim.cmd, "NvimTreeOpen")
  if not ok then
    return false
  end

  -- 打开是异步的，稍等一帧再跳过去
  vim.schedule(function()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
      if ft == "NvimTree" then
        vim.api.nvim_set_current_win(win)
        return
      end
    end
  end)

  return true
end

---在侧栏与编辑区之间智能切换
function M.toggle_sidebar_focus()
  if is_sidebar_win(vim.api.nvim_get_current_win()) then
    if not M.focus_main() then
      vim.notify("没有可切换的编辑窗口", vim.log.levels.INFO)
    end
  else
    M.focus_sidebar()
  end
end

return M
