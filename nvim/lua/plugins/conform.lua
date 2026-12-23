return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      go = { "goimports", "gofumpt", "golangci-lint" },
    },
    formatters = {
      -- Only projects with a golangci-lint config get its formatters (e.g. golines).
      ["golangci-lint"] = {
        condition = function(_, ctx)
          return vim.fs.find({ ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" }, {
            path = ctx.dirname,
            upward = true,
          })[1] ~= nil
        end,
        cwd = require("conform.util").root_file({ ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" }),
      },
    },
  },
}
