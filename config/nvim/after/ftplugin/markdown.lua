vim.opt_local.wrap = true
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2

vim.b.minihipatterns_config = { highlighters = {
  next = { pattern = "%#n[ext]*", group = "MiniTestPass" },
  tags = { pattern = "^tags%:", group = "Boolean" },
  links = { pattern = "https?://[^%s]+", group = "Tag" },
} }
