vim.cmd.highlight "clear"
if vim.fn.exists "syntax_on" then vim.cmd.syntax "reset" end
vim.g.colors_name = "kolir"
if vim.o.background == "dark" then
  require "kolir" {
    fg = "#c0caf5",
    bg = "#1a1b26",
    primary = "#8ba7e4",   -- declarations
    secondary = "#87d56d", -- vars/consts
    muted = "#9f7dd9",     -- keywords
    marker = "#d6ac71",    -- comments, search, warnings
    danger = "#da7972",    -- errors, deletions
  }
else
  require "kolir" { -- source: github.com/projekt0n/github-nvim-theme
    fg = "#1f2328",
    bg = "#f6f8fa",
    primary = "#1863bf",
    secondary = "#196b32",
    muted = "#8e3729",
    marker = "#1d5aa5",
    danger = "#ae3a29",
  }
end
