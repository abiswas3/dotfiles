return {
  dir = "~/Projects/zola-nvim-client",
  -- Only on machines that have the local plugin checkout (the Mac).
  cond = vim.fn.isdirectory(vim.fn.expand "~/Projects/zola-nvim-client") == 1,
  lazy = false,
  config = function()
    require("zola_nvim_client").setup({
      command = "/Users/francis/Projects/zola-lsp/target/debug/zola-lsp",
      content_root = "/Users/francis/Websites/WorkingNotes/content/blog",
    })
  end,
}
