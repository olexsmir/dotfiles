vim.filetype.add {
  extension = {
    gotmpl = "gotmpl",
    vil = "json",
  },
  filename = {
    [".stignore"] = "gitignore",
  },
  pattern = {
    ["%.env%.[%w_.-]+"] = "sh",
  },
}
