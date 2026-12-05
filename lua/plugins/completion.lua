-- 代码补全
return {
  -- LuaSnip：先加载，供 blink.cmp 的 snippets 来源调用
  {
    'L3MON4D3/LuaSnip',
    version = '2.*',
    build = 'make install_jsregexp',
    config = function()
      local ls = require("luasnip")

      -- 加载自定义 snippet：lua/snippets/*.lua
      -- 文件内通过 ls.add_snippets(ft, {...}) 自行注册到对应 filetype
      require("luasnip.loaders.from_lua").load({
        paths = vim.fn.stdpath("config") .. "/lua/snippets",
      })

      -- 让 snippet 在补全菜单中可被选中/展开
      ls.config.setup({
        enable_autosnippets = true,
        store_selection_keys = "<Tab>",
      })
    end,
  },

  -- blink.cmp 新一代补全引擎
  {
    'saghen/blink.cmp',
    lazy = false,
    dependencies = {
      'rafamadriz/friendly-snippets',
      'L3MON4D3/LuaSnip',
    },
    version = '1.*',
    opts = {
      keymap = { 
        preset = 'default',
        ['<Tab>'] = { 'accept', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
        ['<Down>'] = { 'select_next', 'fallback' },
        ['<Up>'] = { 'select_prev', 'fallback' },
        ['<C-n>'] = { 'select_next', 'fallback' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
        ['<C-Space>'] = { 'show', 'show_documentation', 'fallback' },
      },
      appearance = {
        nerd_font_variant = 'mono'
      },
      completion = {
        trigger = {
          show_on_keyword = true,
          show_on_trigger_character = true,
          show_on_accept_on_trigger_character = true,
          show_on_insert_on_trigger_character = true,
          show_on_blocked_trigger_characters = { ' ', '\n', '\t' },
        },
        list = {
          selection = {
            preselect = true,
            auto_insert = false,
          },
        },
        menu = {
          auto_show = true,
        },
        documentation = {
          auto_show = true,
        },
      },
      -- 补全来源：LSP + Snippet（新增 snippets 才能展开 acm 模板）
      sources = {
        default = { 'lsp', 'snippets', 'path', 'buffer' },
        providers = {
          lsp = {
            min_keyword_length = 0,
            -- 只在附加了 LSP 的 buffer 中启用，避免空文件干扰
            enabled = true,
          },
          snippets = {
            min_keyword_length = 1,
          },
          path = {
            min_keyword_length = 2,
          },
          buffer = {
            min_keyword_length = 3,
          },
        },
      },
      signature = {
        enabled = true,
      },
      -- 使用 LuaSnip 作为 snippet 引擎（此项在顶层，不在 sources 里）
      snippets = {
        preset = 'luasnip',
        expand = function(snippet)
          require('luasnip').lsp_expand(snippet)
        end,
        active = function(filter)
          if filter and filter.direction then
            return require('luasnip').jumpable(filter.direction)
          end
          return require('luasnip').in_snippet()
        end,
        jump = function(direction)
          require('luasnip').jump(direction)
        end,
      }
    },
    opts_extend = { "sources.default" },
  },
}
