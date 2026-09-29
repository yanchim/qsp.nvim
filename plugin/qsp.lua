vim.filetype.add({
  extension = {
    qsrc = "qsp",
    qsps = "qsp",
  },
})

vim.api.nvim_create_user_command("QspJump", function()
  require("qsp.navigation").select()
end, { desc = "Jump to a QSP location or argument branch" })
