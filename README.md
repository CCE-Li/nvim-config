# nvim-config

一个为 **ACM 竞赛编程**优化的 Neovim 配置，以 Neovide 为主要运行环境，同时兼容终端。

基于 [lazy.nvim](https://github.com/folke/lazy.nvim) 管理插件，采用 VSCode 风格的左侧固定文件树布局。

---

## ✨ 功能特性

### 🎯 竞赛编程
- **ACM 模板 snippet** — 在 `.cpp` 中输入 `acm` 即可展开完整竞赛模板
- **在线评测** — 集成 `competitest.nvim`，支持主流 OJ 平台、自动抓取测试数据
- **快捷编译运行** — `F5` 编译运行（普通/插入模式均可用）
- **编译错误提示** — 错误直接输出到控制台，便于快速定位

### 🔧 开发环境
- **LSP** — `clangd`（C/C++）、`lua_ls`、`pyright`/`ruff`、`rust_analyzer`、`ts_ls` 等
- **LSP 附着提示** — 服务器挂载时右上角显示 `LSP attached: xxx`
- **代码补全** — `blink.cmp` + `LuaSnip`，支持 LSP / Snippet / 路径 / 缓冲区四种来源
- **语法高亮** — `nvim-treesitter`，精确的增量高亮与缩进
- **格式化** — `<leader>f` 调用 `clang-format` 格式化当前文件
- **括号匹配** — 智能括号匹配与自动缩进
- **代码注释** — `Comment.nvim`，`gcc` / `gc` 快捷注释

### 🎨 界面
- **主题** — Tokyo Night（`tokyonight-storm`）
- **固定侧栏** — `edgy.nvim` 托管 `nvim-tree` 为左侧常驻栏，位置稳固不跳动
- **玻璃效果** — Neovide 透明背景与模糊
- **状态栏** — 简洁的 `lualine`
- **标签栏** — `barbar.nvim`
- **启动画面** — 纯净空画面，无启动仪表盘干扰

### 💾 工作区会话
- **自动保存** — 退出时自动保存打开的文件、分屏布局、光标位置
- **自动恢复** — 无参数启动 `nvim` 时自动还原上次工作区
- **智能跳过** — `nvim foo.cpp` 或 `nvim -c "..."` 时不恢复，避免干扰显式意图

---

## ⌨️ 快捷键

> 前缀 `<leader>` 为 **空格键**。在文件树内按 `g?` 可查看 nvim-tree 全部原生键位。

### 文件树 / 侧栏

| 按键 | 功能 |
|---|---|
| `F2` | 切换文件树显示/隐藏 |
| `<C-h>` | 跳到左侧栏（**未打开则自动打开**） |
| `<C-l>` | 回到主编辑区 |
| `<CR>` / `o` | 打开文件并自动跳到编辑区；打开目录则留在树内 |
| `a` | 新建文件/文件夹 |
| `d` | 删除 |
| `r` | 重命名 |
| `y` | 复制文件名 |
| `m` | 添加书签 |
| `g?` | 查看全部原生快捷键 |

### 窗口 / 窗格

| 按键 | 功能 |
|---|---|
| `<A-h/j/k/l>` | 窗格焦点切换（普通/插入/终端模式） |
| `<A-H/J/K/L>` | 调整窗格宽高 |
| `<leader>ws` / `<leader>wv` | 水平 / 垂直分屏 |
| `<leader>wx` | 关闭当前窗格 |
| `<leader>we` | 均分所有窗格 |
| `<leader>wz` | 最大化 / 还原当前窗格 |
| `<leader>wt` | 在底部打开终端 |

### 工作区会话

| 按键 | 功能 |
|---|---|
| `<leader>ss` | 保存当前工作区 |
| `<leader>sr` | 恢复上次工作区 |
| `<leader>sd` | 删除已保存的工作区 |

### 文件操作

| 按键 | 功能 |
|---|---|
| `Ctrl + N` | 在当前目录创建新的 C++ 文件（新标签页） |
| `Ctrl + Shift + N` | 在当前目录创建新的 C++ 文件（当前标签页） |
| `<leader>rn` | 重命名当前文件 |
| `<leader>mv` | 移动当前文件到其他目录 |
| `<leader>f` | 用 clang-format 格式化当前文件 |

### 命令 / 界面

| 命令 / 按键 | 功能 |
|---|---|
| `:exit` | **退出整个 Neovim**（等价 `:qa`） |
| `:exit!` | 强制退出（等价 `:qa!`） |
| `:xit` / `:wq` | 保存并关闭**当前窗口**（原生行为） |
| `F11` | 切换全屏 |
| `F12` / `Shift+F12` | 降低 / 提高 Neovide 透明度 |
| `F1` | 在终端缓冲中打开 Yazi |

---

## 📁 配置结构

```
nvim/
├── init.lua                    # 主入口：按序加载各模块
├── lua/
│   ├── core/
│   │   ├── options.lua         # 全局选项（行号/缩进/编码/鼠标）
│   │   ├── keymaps.lua         # 快捷键映射
│   │   └── autocmds.lua        # 自动命令（文件类型缩进等）
│   ├── plugins/
│   │   ├── plugins.lua         # 插件清单（汇总各模块）
│   │   ├── init.lua            # lazy.nvim 引导
│   │   ├── theme.lua           # 主题（tokyonight）
│   │   ├── syntax.lua          # treesitter 语法高亮
│   │   ├── completion.lua      # blink.cmp + LuaSnip
│   │   ├── lsp.lua             # LSP / mason
│   │   ├── comment.lua         # Comment.nvim
│   │   ├── acm.lua             # competitest 竞赛工具
│   │   ├── ui.lua              # barbar / lualine / 缩进线等
│   │   ├── file.lua            # nvim-tree 文件树
│   │   ├── edgy.lua            # 边缘栏布局（固定侧栏）
│   │   ├── panes.lua           # smart-splits 窗格管理
│   │   └── session.lua         # 项目管理
│   ├── modules/
│   │   ├── lsp.lua             # LSP 服务器详细配置
│   │   ├── session.lua         # 工作区会话保存/恢复
│   │   ├── panes.lua           # 侧栏焦点切换逻辑
│   │   ├── bracket.lua         # 括号匹配与自动缩进
│   │   ├── clang-format.lua    # 格式化
│   │   └── acm.lua             # ACM 模板内容
│   ├── snippets/
│   │   └── cpp.lua             # ACM 模板 snippet 定义
│   └── ui/
│       └── neovide.lua         # Neovide 专属配置
└── lazy-lock.json              # 插件版本锁定
```

---

## 🛠️ 安装

### 环境要求

- **Neovim 0.11+**（本配置使用原生 `vim.lsp.config` / `vim.lsp.enable`）
- Git
- C++ 编译器（`g++` / `clang++`）
- `clangd`（C/C++ LSP）
- 可选：`ripgrep`、`fd`、`yazi`
- 可选：Neovide（获得透明背景等视觉效果）

### 步骤

1. 备份现有配置：
   ```bash
   mv ~/.config/nvim ~/.config/nvim.backup
   ```

2. 克隆仓库：
   ```bash
   git clone git@github.com:CCE-Li/nvim-config.git ~/.config/nvim
   ```

3. 启动 Neovim：
   ```bash
   nvim
   ```

4. 首次启动会自动安装 `lazy.nvim` 与全部插件，可能需要几分钟。

5. 检查环境：
   ```vim
   :checkhealth
   ```

> **Windows 用户**：配置默认位于 `%LOCALAPPDATA%\nvim`。

---

## 🎯 ACM 竞赛用法

### 模板

新建 `.cpp` 文件后，在**插入模式**输入 `acm`，补全菜单会出现「ACM 竞赛模板」，按 `<Tab>` 或 `<CR>` 展开：

```cpp
#include<bits/stdc++.h>
#define int long long
#define endl '\n'
using namespace std;

void solve() {
  █                 ← 光标自动落在这里
}

signed main() {
  ios::sync_with_stdio(false);
  cin.tie(0); cout.tie(0);

  int _ = 1; // cin >> _;
  while (_--) solve();

  return 0;
}
```

> 如需新增/修改模板，编辑 [lua/snippets/cpp.lua](lua/snippets/cpp.lua)。
> 若要恢复「新建文件自动插入模板」的旧行为，取消 [lua/core/autocmds.lua](lua/core/autocmds.lua) 顶部的注释。

### 编译运行

- `F5` 编译并运行当前文件
- 编译错误显示在控制台
- OJ 相关操作使用 `competitest.nvim`（支持自动抓取测试数据、一键提交）

---

## 🦀 Rust 用法

- 打开 `.rs` 文件后自动启用 `rust_analyzer`
- `F5`：若向上能找到 `Cargo.toml` 则执行 `cargo run`，否则退回单文件 `rustc`
- `F6`：选择当前目录的 `.txt` 作为标准输入运行

```bash
rustup default stable
rustup component add rustfmt clippy
```

---

## 🔧 自定义

### 切换主题

编辑 [lua/plugins/theme.lua](lua/plugins/theme.lua)：

```lua
-- 当前使用
vim.cmd([[colorscheme tokyonight-storm]])

-- 改用 catppuccin：取消该文件下方注释块，并删除 tokyonight 段
```

### 修改快捷键

编辑 [lua/core/keymaps.lua](lua/core/keymaps.lua)。

### 添加插件

在 [lua/plugins/plugins.lua](lua/plugins/plugins.lua) 中注册新的模块文件。

### 调整侧栏宽度

编辑 [lua/plugins/edgy.lua](lua/plugins/edgy.lua) 中 `left` 下的 `size = { width = 0.22 }`（占屏幕比例）。

---

## 🐛 常见问题

**clangd 无法识别 `bits/stdc++.h`**

本配置已为 clangd 注入 g++ 的默认 include 路径（`fallbackFlags`）。若仍失败，请确认系统已安装完整 GCC 工具链。

**侧栏没有出现**

按 `<F2>` 或执行 `:NvimTreeOpen`。若仍未出现，执行 `:Lazy sync` 安装 `edgy.nvim`。

**插件加载失败**

```vim
:Lazy sync
```

**配置加载报错**

```vim
:messages
```

**`LSP attached` 提示不出现**

该提示仅在 LSP 服务器成功挂载时触发。确认对应文件类型已安装 LSP（`:Mason` 查看）。

---

## 📝 更新日志

### 2026-12-05
- ✅ 引入 `edgy.nvim`，文件树改为左侧固定栏
- ✅ 新增 `<C-h>` / `<C-l>` 侧栏与编辑区焦点切换
- ✅ 新增工作区会话自动保存/恢复（`modules/session.lua`）
- ✅ 新增 ACM 模板 snippet，输入 `acm` 展开
- ✅ 启用 blink.cmp 的 snippets / path / buffer 补全来源
- ✅ 移除启动仪表盘（alpha-nvim），空启动保持纯净
- ✅ `:exit` 重定向为 `:qa`（退出整个 Neovim）
- ✅ 修复 `<leader>ss/sr/sd` 指向不存在命令的问题
- ✅ nvim-tree 回到原生键位，移除自定义右键菜单
- ✅ 停用未生效的 catppuccin 主题，消除空转开销
- ✅ 仓库更名为 `nvim-config`

<details>
<summary>更早的更新记录</summary>

### 2026-02-24
- ✅ 配置新建文件快捷键
- ✅ 完善鼠标选择模式
- ✅ 优化换行缩进

### 2026-02-23
- ✅ 配置窗口移动快捷键
- ✅ 隐藏窗口任务栏
- ✅ 优化鼠标选择功能

### 2026-02-21
- ✅ 添加 Alt + Ctrl + 方向键切换标签页

### 2026-02-20
- ✅ 美化窗口界面
- ✅ 安装 nvim-tree 文件管理器
- ✅ 优化窗口快捷键

### 2026-02-19
- ✅ 解决 clangd 无法识别 bits/stdc++.h 的 bug

### 2026-02-17
- ✅ 适配 clangd 语法检测
- ✅ 将编译错误输出到控制台

### 2026-02-16
- ✅ 配置启动时切换英文输入法
- ✅ 添加大括号缩进
- ✅ 普通模式复制粘贴与 Windows 同步
- ✅ 插入模式支持 F5
- ✅ 重新排版配置文件

</details>

---

## 📄 许可证

MIT License
