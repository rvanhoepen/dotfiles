-- Blood language support: filetype, tree-sitter parser and `blood lsp`.

vim.filetype.add({
  extension = { blood = "blood" },
})

return {
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").blood = {
            install_info = {
              url = "https://github.com/anomalyco/tree-sitter-blood",
              queries = "queries",
            },
          }
        end,
      })
    end,
    opts = {
      ensure_installed = { "blood" },
      -- The upstream indents.scm uses Zed-style captures (@indent/@outdent)
      -- that nvim-treesitter does not understand.
      indent = { disable = { "blood" } },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        blood = {
          mason = false,
          cmd = { "blood", "lsp" },
          filetypes = { "blood" },
          root_markers = { "package.blood", ".git" },
        },
      },
    },
  },
}
