vim.loader.enable()
--- helpers =========================================================
local function map(mode, from, to, buffer)
  vim.keymap.set(mode, from, to, { silent = true, buffer = buffer or false })
end
Config = { map = map }
local grp = vim.api.nvim_create_augroup("olexsmir", { clear = true })
local function autocmd(ev, opts)
  vim.api.nvim_create_autocmd(ev, vim.tbl_extend("force", { group = grp }, opts))
end
local function aucmd(ev, pattern, callback, once)
  autocmd(ev, { pattern = pattern, callback = callback, once = once })
end

--- options ==========================================================
require("vim._core.ui2").enable { enable = true }

vim.g.mapleader = " "
vim.g.maplocalleader = "-"

vim.schedule(function() vim.o.clipboard = "unnamedplus" end)
vim.schedule(function()
  vim.diagnostic.config {
    virtual_text = { virt_text_pos = "eol", current_line = false },
    float = { source = "if_many" },
    signs = { text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.HINT] = "",
      [vim.diagnostic.severity.INFO] = "",
    } },
  }
end)

vim.cmd.colorscheme "kolir"

vim.o.smartindent = true
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.tabstop = 4

-- TODO: some of those could possibly be removed
vim.o.exrc = true
vim.o.secure = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.cursorline = true
vim.o.termguicolors = true
vim.o.infercase = true
vim.o.completeopt = "menuone,noselect,noinsert,fuzzy,popup"
vim.o.tabclose = "uselast"
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.pumheight = 8
vim.o.scrolloff = 14
vim.o.sidescrolloff = 16
vim.o.smoothscroll = true
vim.o.signcolumn = "yes"
vim.o.title = true
vim.o.wrap = false
vim.o.foldenable = false
vim.o.undofile = true
vim.o.swapfile = false
vim.o.writebackup = false

vim.o.spell = false
vim.o.spelllang = "en_us,uk"

vim.o.laststatus = 0
vim.o.showmode = false
vim.o.ruler = true
vim.o.rulerformat = "%45(%=%{%v:lua.require'ruler'()%}%)"

vim.o.list = true
vim.opt.listchars = {
  space = "·",
  trail = "~",
  tab = "│·",
}

--- aucmd ============================================================
aucmd("TextYankPost", nil, function() vim.hl.hl_op { higroup = "Visual" } end)
aucmd("BufReadPost", "*", function() vim.fn.setpos(".", vim.fn.getpos "'\"") end)

aucmd("VimResized", nil, function()
  vim.cmd "tabdo wincmd ="
  vim.cmd("tabnext " .. vim.fn.tabpagenr())
end)

autocmd("FileType", { pattern = { "help", "man" }, command = "wincmd L" })
aucmd("FileType", "*", function()
  vim.opt_local.formatoptions:append "l" -- long lines not broken in insert mode
  vim.opt_local.formatoptions:append "1" -- don't break a line after a one-letter word

  vim.opt_local.formatoptions:remove "c" -- autowrap comments using textwidth with leader
  vim.opt_local.formatoptions:remove "r" -- don't auto-insert comment leader on enter in insert
  vim.opt_local.formatoptions:remove "o" -- don't auto-insert comment leader on o/O in normal
  vim.opt_local.formatoptions:remove "n" -- don't recognizes numbered lists
  vim.opt_local.formatoptions:remove "2" -- don't use the indent of second paragraph line
end)

aucmd("TermOpen", "term://*", function()
  vim.cmd.startinsert()
  map("n", "<leader>q", "<cmd>hide<CR>", true)
  vim.opt_local.sidescrolloff = 0
end)
aucmd("TermRequest", nil, function(ev)
  local pwd, n = string.gsub(ev.data.sequence, "\027]7;file://[^/]*", "")
  if n <= 0 then return end
  if vim.fn.isdirectory(pwd) == 0 then return end
  if vim.api.nvim_get_current_buf() ~= ev.buf then return end
  vim.cmd.cd(pwd)
end)

--- keymap ===========================================================
for _, k in ipairs { "grn", "grr", "grx", "gri", "grt" } do vim.keymap.del("n", k) end
vim.keymap.del({ "n", "x" }, "gra")

map("i", "<c-r><c-d>", "<c-r>=strftime('%F')<cr>")

map("t", "<esc><esc>", "<C-\\><C-n>")
map("i", "jk", "<esc>")
map("n", "gd", "<C-]>") -- tags ux
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<leader>q", "<cmd>quit!<cr>")
map("n", "<leader>w", "<cmd>update<cr>")
map("n", "<leader>h", "<cmd>nohlsearch<cr>")
map("n", "<leader>u", "<cmd>Undotree<cr>")
map("n", "<leader>n", "<cmd>e ~/org/todo.md<cr>")
map({ "n", "x" }, "<leader>z", "1z=")
map("v", "<", "<gv")
map("v", ">", ">gv")

map("n", "<C-h>", "<cmd>wincmd h<cr>")
map("n", "<C-j>", "<cmd>wincmd j<cr>")
map("n", "<C-k>", "<cmd>wincmd k<cr>")
map("n", "<C-l>", "<cmd>wincmd l<cr>")
map("n", "<A-h>", "<cmd>tabprev<cr>")
map("n", "<A-l>", "<cmd>tabnext<cr>")
map("t", "<A-h>", "<cmd>tabprev<cr>")
map("t", "<A-l>", "<cmd>tabnext<cr>")
map("t", "<C-h>", "<C-\\><C-N><C-w><C-h>")
map("t", "<C-j>", "<C-\\><C-N><C-w><C-j>")
map("t", "<C-k>", "<C-\\><C-N><C-w><C-k>")
map("t", "<C-l>", "<C-\\><C-N><C-w><C-l>")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>")
map("n", "<C-Down>", "<cmd>resize +2<cr>")
map("n", "<C-Up>", "<cmd>resize -1<cr>")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>")

map("n", "<C-q>", function()
  for _, win in ipairs(vim.fn.getwininfo()) do
    if win.quickfix == 1 and win.loclist == 0 then
      vim.cmd.cclose()
      return
    end
  end
  vim.cmd.copen()
end)

--- plugins  =========================================================
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
for _, p in ipairs {
  "netrw", "netrwPlugin", "netrwSettings", "netrwFileHandlers", "nvim_dir_plugin",
  "gzip", "zip", "zipPlugin", "tar", "tarPlugin",
  "getscript", "getscriptPlugin", "vimball", "vimballPlugin", "remote_plugins", "rrhelper",
  "tohtml", "2html_plugin",
  "logipat", "matchit",
} do vim.g["loaded_" .. p] = 1 end

vim.cmd.packadd "nvim.undotree"
vim.cmd.packadd "cfilter"

vim.schedule(function()
  -- ln -s ~/code/gopher.nvim ~/.local/share/nvim/site/pack/my-plugins/opt/gopher.nvim
  vim.cmd.packadd "gopher.nvim"

  vim.cmd.packadd "utest.nvim"
  require("utest").setup {}
  map("n", "<leader>tn", require("utest").run)
  map("n", "<leader>tt", require("utest").run_file)
  map("n", "<leader>tc", require("utest").cancel)
  map("n", "<leader>tr", require("utest").clear)
  map("n", "<leader>tq", require("utest").qf)
end)

aucmd("PackChanged", "*", function(ev)
  local name, kind = ev.data.spec.name, ev.data.kind
  if name == "nvim-treesitter" and kind == "update" then
    if not ev.data.active then vim.cmd.packaadd "nvim-treesitter" end
    vim.cmd.TSUpdate()
  end
end)

vim.pack.add {
  { src = "https://github.com/tpope/vim-surround",                      version = "master" },
  { src = "https://github.com/tpope/vim-speeddating",                   version = "master" },
  { src = "https://github.com/tpope/vim-repeat",                        version = "master" },
  { src = "https://github.com/wakatime/vim-wakatime",                   version = vim.version.range "*" },
  { src = "https://github.com/j-hui/fidget.nvim",                       version = vim.version.range "*" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter",         version = vim.version.range "*" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-context", version = vim.version.range "*" },
  { src = "https://github.com/folke/snacks.nvim",                       version = vim.version.range "*" },
  { src = "https://github.com/lewis6991/gitsigns.nvim",                 version = vim.version.range "*" },
  { src = "https://github.com/echasnovski/mini.nvim",                   version = vim.version.range "*" },
  { src = "https://github.com/saghen/blink.cmp",                        version = vim.version.range "1.*" },

}

vim.schedule(function() require("treesitter-context").setup { max_lines = 3 } end)
aucmd("FileType", "*", function(ev)
  if not ev.match or ev.match == "" or ev.match == "text" then vim.treesitter.stop() end
  pcall(vim.treesitter.start, ev.buf)
end)

vim.schedule(function()
  require("fidget").setup {
    progress = { display = {
      render_limit = 2,
      done_ttl = 2,
    } },
  }
end)

do
  local function wrap(mod, fn, opts)
    return function() return Snacks[mod][fn](opts or {}) end
  end
  map("n", "<leader>b", wrap("picker", "buffers"))
  map("n", "<leader>d", wrap("picker", "diagnostics"))
  map("n", "<leader>f", wrap("picker", "smart"))
  map("n", "<leader>sd", wrap("picker", "git_diff"))
  map("n", "<leader>sg", wrap("picker", "grep", { args = { "-i" } }))
  map("n", "<leader>sh", wrap("picker", "help"))
  map("n", "<leader>sr", wrap("picker", "recent"))
  map("n", "<leader>ss", wrap("picker", "resume"))
  map("n", "<leader>st", wrap("picker", "tags"))
  require("snacks").setup {
    picker = {
      enabled = true,
      main = { current = true },
      layout = {
        preset = "ivy",
        layout = { height = 25 },
      },
      win = { input = { keys = {
        ["<Esc>"] = { "close", mode = { "n", "i" } },
      } } },
      sources = {
        select = { layout = { preset = "ivy" } },
        spelling = { layout = { preset = "ivy" } },
        smart = { multi = { "buffers", "files" } },
      },
    },
  }
end

do
  local function wrap(fn)
    return function() return require("gitsigns")[fn]() end
  end
  map("n", "]g", wrap "next_hunk")
  map("n", "[g", wrap "prev_hunk")
  map("n", "<leader>gs", wrap "stage_hunk")
  map("n", "<leader>gS", wrap "undo_stage_hunk")
  map("n", "<leader>gr", wrap "reset_hunk")
  map("n", "<leader>gb", wrap "blame")
  require("gitsigns").setup {
    numhl = true,
    signcolumn = false,
    current_line_blame = true,
    current_line_blame_opts = {
      virt_text_pos = "eol",
      delay = 300,
    },
  }
end

do
  map("n", "<leader>c", function() MiniBufremove.delete() end)
  map("n", "<leader>e", function()
    local path = vim.api.nvim_buf_get_name(0)
    if path == nil or vim.startswith(path, "term://") or vim.fn.filereadable(path) == 0 then
      path = vim.uv.cwd() or ""
    end
    MiniFiles.open(path, true)
    MiniFiles.reveal_cwd()
  end)

  aucmd("User", "MiniFilesBufferCreate", function(ev)
    vim.schedule(function()
      vim.api.nvim_set_option_value("buftype", "acwrite", { buf = 0 })
      vim.api.nvim_create_autocmd("BufWriteCmd", {
        callback = function() require("mini.files").synchronize() end,
        buffer = ev.data.buf_id,
      })
    end)
  end)

  vim.schedule(function()
    require("mini.ai").setup {}
    require("mini.bufremove").setup { silent = true }
    require("mini.comment").setup {}
    require("mini.pairs").setup {}
    require("mini.splitjoin").setup {}
  end)

  require("mini.icons").setup {}
  require("mini.files").setup {
    content = {
      filter = function(f)
        return not vim.tbl_contains({
          ".git", ".jj",
          ".bin", ".docker", ".tests",
          "build", "dist", "_build", "target", "node_modules",
        }, f.name)
      end,
    },
    mappings = {
      synchronize = "<cr>",
      go_in = "",
      go_in_plus = "l",
    },
  }
end

do -- TODO: drop me
  require("blink.cmp").setup {
    keymap = {
      preset = "enter",
      ["<C-u>"] = { "scroll_documentation_up", "fallback" },
      ["<C-d>"] = { "scroll_documentation_down", "fallback" },
      ["<C-l>"] = { "snippet_forward", "accept", "fallback" },
    },
    completion = { documentation = {
      auto_show = true,
      auto_show_delay_ms = 300,
    } },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
  }
  vim.lsp.config("*", {
    flags = { debounce_text_changes = 150 },
    capabilities = require("blink.cmp").get_lsp_capabilities(),
  })
end

--- lsp ==============================================================
vim.lsp.enable { "clerk", "gleam", "gopls", "lua_ls", "ts_ls" }
aucmd("LspAttach", nil, function(ev)
  local buf = ev.buf
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  if not client then error "couldn't get an lsp server" end

  vim.bo[buf].omnifunc = 'v:lua.MiniCompletion.completefunc_lsp'

  if client.name ~= "clerk" then client.server_capabilities.semanticTokensProvider = nil end
  if client:supports_method(vim.lsp.protocol.Methods.textDocument_codeLens) then
    vim.lsp.codelens.enable(true, { bufnr = buf })
  end

  map("n", "gd", Snacks.picker.lsp_definitions, buf)
  map("n", "gr", Snacks.picker.lsp_references, buf)
  map("n", "gi", Snacks.picker.lsp_implementations, buf)
  map("n", "gl", vim.diagnostic.open_float, buf)
  map({ "n", "x" }, "<leader>la", vim.lsp.buf.code_action, buf)
  map("n", "<leader>lf", function() vim.lsp.buf.format { async = true } end, buf)
  map("n", "<leader>ll", vim.lsp.codelens.run, buf)
  map("n", "<leader>lr", vim.lsp.buf.rename, buf)
  map("n", "<leader>lS", Snacks.picker.lsp_symbols, buf)
  map("n", "<leader>ls", Snacks.picker.lsp_workspace_symbols, buf)
  map("n", "<leader>li", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }, { bufnr = buf })
    vim.print "Inlay hints toggled"
  end, buf)
end)
