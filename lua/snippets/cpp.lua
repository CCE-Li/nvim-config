-- ACM 竞赛模板 snippet（LuaSnip 格式）
-- 用法：在 .cpp 文件里输入 acm，补全菜单中选中即可展开
--
-- 注意 LuaSnip 的换行规则：
--   同一个 t({ "a", "b" }) 内的元素 → 各占一行
--   多个 t(...) 之间          → 直接拼接，不自动换行
-- 所以这里把所有行放进同一个 t() 的数组里，保证换行正确。

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

-- ACM 竞赛模板
-- i(1) 是展开后光标停留的位置（solve 函数体内）
local acm_template = s("acm", {
  t({
    "#include<bits/stdc++.h>",
    "#define int long long",
    "#define endl '\\n'",
    "using namespace std;",
    "",
    "void solve() {",
    "  ",
  }),
  i(1, ""),
  t({
    "",      -- 占位：确保 "}" 另起一行，不吸附到 solve 体内
    "}",
    "",
    "signed main() {",
    "  ios::sync_with_stdio(false);",
    "  cin.tie(0); cout.tie(0);",
    "",
    "  int _ = 1; // cin >> _;",
    "  while (_--) solve();",
    "",
    "  return 0;",
    "}",
  }),
}, { desc = "ACM 竞赛模板" })

-- 同时注册到 cpp 和 c
ls.add_snippets("cpp", { acm_template })
ls.add_snippets("c", { acm_template })

return {}
